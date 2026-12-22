import { lookup as dnsLookup } from "node:dns/promises";
import type { IncomingMessage } from "node:http";
import { request, type RequestOptions } from "node:https";
import { isIP, type LookupFunction } from "node:net";
import { pipeline, type Readable } from "node:stream";
import { createBrotliDecompress, createGunzip, createInflate } from "node:zlib";

import { bareHost, parseHttpsUrl, resolvePublicAddresses, type LookupAll } from "./addressGuard";

export const MAX_REDIRECTS = 5;
export const MAX_PAGE_BYTES = 2 * 1024 * 1024;
export const PAGE_TIMEOUT_MS = 10_000;

export type PageFailure = "blocked" | "redirects" | "status" | "type" | "size" | "timeout" | "network";

/** Der Grund steht nur im Protokoll. Die App erfährt ihn nicht, sonst ließen sich Netze abtasten. */
export class PageError extends Error {
  constructor(readonly kind: PageFailure) {
    super(kind);
  }
}

export interface PinnedResponse {
  status: number;
  location: string | undefined;
  contentType: string;
  contentEncoding: string;
  body: Readable;
}

export type PinnedRequest = (
  url: URL,
  addresses: string[],
  signal: AbortSignal,
) => Promise<PinnedResponse>;

export interface FetchPageDeps {
  lookup: LookupAll;
  request: PinnedRequest;
  timeoutMs: number;
}

/**
 * Verbindet nur mit den schon geprüften Adressen. Ein zweiter DNS-Aufruf mit
 * anderer Antwort (DNS-Rebinding) ist damit ausgeschlossen. Zertifikat und SNI
 * gelten weiter für den Hostnamen.
 */
export function requestPinned(
  url: URL,
  addresses: string[],
  signal: AbortSignal,
  tls: Pick<RequestOptions, "ca"> = {},
): Promise<PinnedResponse> {
  const pinned = addresses.map((address) => ({ address, family: isIP(address) }));
  const lookup: LookupFunction = (_host, options, callback) => {
    if (options.all) callback(null, pinned);
    else callback(null, pinned[0]?.address ?? "", pinned[0]?.family);
  };
  const host = bareHost(url);
  return new Promise((resolve, reject) => {
    const outgoing = request(
      {
        ...tls,
        host,
        port: url.port || 443,
        path: `${url.pathname}${url.search}`,
        ...(isIP(host) === 0 ? { servername: host } : {}),
        method: "GET",
        agent: false,
        lookup,
        signal,
        headers: {
          accept: "text/html",
          "accept-encoding": "gzip, deflate, br",
          "accept-language": "de,en;q=0.8",
          "user-agent": "Mozilla/5.0 (compatible; RecipeImport/1.0)",
        },
      },
      (response: IncomingMessage) => {
        // Bricht die Verbindung nach dem Kopf ab, meldet es das Lesen des Inhalts.
        response.on("error", () => undefined);
        resolve({
          status: response.statusCode ?? 0,
          location: response.headers.location,
          contentType: response.headers["content-type"] ?? "",
          contentEncoding: response.headers["content-encoding"] ?? "",
          body: response,
        });
      },
    );
    outgoing.on("error", reject);
    outgoing.end();
  });
}

const defaultDeps: FetchPageDeps = {
  lookup: async (host) => (await dnsLookup(host, { all: true })).map(({ address }) => address),
  request: requestPinned,
  timeoutMs: PAGE_TIMEOUT_MS,
};

function decode(response: PinnedResponse): Readable {
  const encoding = response.contentEncoding.trim().toLowerCase();
  if (encoding === "" || encoding === "identity") return response.body;
  const decoders = {
    gzip: createGunzip,
    "x-gzip": createGunzip,
    deflate: createInflate,
    br: createBrotliDecompress,
  };
  if (!Object.hasOwn(decoders, encoding)) throw new PageError("type");
  const decoder = decoders[encoding as keyof typeof decoders]();
  // Fehler landen über pipeline im Decoder und damit beim Lesen in readLimited.
  pipeline(response.body, decoder, () => undefined);
  return decoder;
}

/** Zählt nach dem Entpacken, damit eine kleine Antwort nicht riesig werden kann. */
async function readLimited(stream: Readable): Promise<Buffer> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const chunk of stream) {
    const buffer = chunk as Buffer;
    size += buffer.length;
    if (size > MAX_PAGE_BYTES) throw new PageError("size");
    chunks.push(buffer);
  }
  return Buffer.concat(chunks);
}

function toText(bytes: Buffer, contentType: string): string {
  const declared =
    /charset\s*=\s*["']?([\w-]+)/i.exec(contentType)?.[1] ??
    /<meta[^>]{0,200}charset\s*=\s*["']?([\w-]+)/i.exec(bytes.subarray(0, 2_048).toString("latin1"))?.[1];
  try {
    return new TextDecoder(declared ?? "utf-8").decode(bytes);
  } catch {
    // Unbekannter Zeichensatz: UTF-8 ist die beste Annahme.
    return new TextDecoder().decode(bytes);
  }
}

async function follow(start: URL, deps: FetchPageDeps, signal: AbortSignal): Promise<string> {
  let url = start;
  for (let redirects = 0; ; redirects += 1) {
    const addresses = await resolvePublicAddresses(url, deps.lookup);
    if (addresses === null) throw new PageError("blocked");
    signal.throwIfAborted();
    const response = await deps.request(url, addresses, signal);
    try {
      if ([301, 302, 303, 307, 308].includes(response.status)) {
        if (redirects === MAX_REDIRECTS) throw new PageError("redirects");
        const next = parseHttpsUrl(response.location ?? "", url);
        if (response.location === undefined || next === null) throw new PageError("blocked");
        url = next;
        continue;
      }
      if (response.status !== 200) throw new PageError("status");
      if (!/^text\/html\s*(;|$)/i.test(response.contentType.trim())) throw new PageError("type");
      return toText(await readLimited(decode(response)), response.contentType);
    } finally {
      response.body.destroy();
    }
  }
}

/** Holt eine öffentliche Seite als Text. Wirft nur {@link PageError}. */
export async function fetchPage(start: URL, deps: FetchPageDeps = defaultDeps): Promise<string> {
  const controller = new AbortController();
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      reject(new PageError("timeout"));
      controller.abort();
    }, deps.timeoutMs);
  });
  try {
    return await Promise.race([follow(start, deps, controller.signal), timeout]);
  } catch (error) {
    throw error instanceof PageError ? error : new PageError("network");
  } finally {
    clearTimeout(timer);
  }
}
