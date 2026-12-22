import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { createServer, type Server } from "node:https";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { Readable } from "node:stream";
import { brotliCompressSync, gzipSync } from "node:zlib";

import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";

import { parseHttpsUrl, type LookupAll } from "../../src/ai/addressGuard";
import {
  fetchPage,
  MAX_PAGE_BYTES,
  MAX_REDIRECTS,
  requestPinned,
  type FetchPageDeps,
  type PinnedRequest,
  type PinnedResponse,
} from "../../src/ai/fetchPage";

interface Answer { status?: number; location?: string; type?: string; encoding?: string; body?: Buffer | string }

const respond = (answer: Answer): PinnedResponse => ({
  status: answer.status ?? 200,
  location: answer.location,
  contentType: answer.type ?? "text/html; charset=utf-8",
  contentEncoding: answer.encoding ?? "",
  body: Readable.from([Buffer.from(answer.body ?? "<p>ok</p>")]),
});

function deps(pages: Record<string, Answer>, hosts: Record<string, string[]> = {}) {
  const request = vi.fn<PinnedRequest>((url) => Promise.resolve(respond(pages[url.href] ?? { status: 404 })));
  const lookup = vi.fn<LookupAll>((host) => Promise.resolve(hosts[host] ?? ["93.184.216.34"]));
  return { request, lookup, timeoutMs: 1_000 } satisfies FetchPageDeps;
}

const load = (raw: string, d: FetchPageDeps) => {
  const url = parseHttpsUrl(raw);
  if (url === null) throw new Error("URL");
  return fetchPage(url, d);
};
const START = "https://example.com/";

describe("fetchPage", () => {
  it("liefert den Text und verbindet nur mit der geprüften Adresse", async () => {
    const d = deps({ [START]: { body: "<p>Käse</p>" } });
    await expect(load(START, d)).resolves.toBe("<p>Käse</p>");
    expect(d.lookup).toHaveBeenCalledExactlyOnceWith("example.com");
    expect(d.request.mock.calls[0]?.[1]).toEqual(["93.184.216.34"]);
  });

  it("folgt Weiterleitungen und prüft jeden Host neu", async () => {
    const d = deps({ [START]: { status: 301, location: "https://www.example.com/x" }, "https://www.example.com/x": { status: 302, location: "/y" }, "https://www.example.com/y": {} });
    await expect(load(START, d)).resolves.toBe("<p>ok</p>");
    expect(d.lookup.mock.calls.map(([host]) => host)).toEqual(["example.com", "www.example.com", "www.example.com"]);
  });

  it.each([
    "https://intern.example/", "http://example.com/", "https://127.0.0.1/", "https://[::ffff:169.254.169.254]/", "https://example.com:8080/",
    "https://metadata.google.internal/", "file:///etc/passwd", "//10.0.0.1/", "https://user:pw@example.com/",
  ])("bricht bei Weiterleitung nach %s ab, ohne zu verbinden", async (location) => {
    const d = deps({ [START]: { status: 302, location } }, { "intern.example": ["10.0.0.5"] });
    await expect(load(START, d)).rejects.toMatchObject({ kind: "blocked" });
    expect(d.request).toHaveBeenCalledTimes(1);
  });

  it("sperrt denselben Host, wenn DNS bei der Weiterleitung plötzlich intern antwortet", async () => {
    const d = deps({ [START]: { status: 302, location: "/zwei" } });
    d.lookup.mockResolvedValueOnce(["93.184.216.34"]).mockResolvedValueOnce(["127.0.0.1"]);
    await expect(load(START, d)).rejects.toMatchObject({ kind: "blocked" });
    expect(d.request).toHaveBeenCalledTimes(1);
  });

  it("erlaubt genau fünf Weiterleitungen", async () => {
    const chain = (length: number) => Object.fromEntries(
      Array.from({ length }, (_, i) => [i === 0 ? START : `${START}${i}`, { status: 302, location: `/${i + 1}` }] as [string, Answer]),
    );
    const last = `${START}${MAX_REDIRECTS}`;
    await expect(load(START, deps({ ...chain(MAX_REDIRECTS), [last]: {} }))).resolves.toBe("<p>ok</p>");
    await expect(load(START, deps(chain(MAX_REDIRECTS + 1)))).rejects.toMatchObject({ kind: "redirects" });
  });

  it.each([
    [{ status: 403 }, "status"], [{ status: 500 }, "status"], [{ status: 302 }, "blocked"],
    [{ type: "application/pdf" }, "type"], [{ type: "" }, "type"], [{ type: "text/htmlx" }, "type"], [{ encoding: "zstd" }, "type"],
    [{ encoding: "gzip", body: "kein gzip" }, "network"],
  ] as [Answer, string][])("weist %j mit %s ab", async (answer, kind) => {
    await expect(load(START, deps({ [START]: answer }))).rejects.toMatchObject({ kind });
  });

  it("begrenzt die Größe, auch nach dem Entpacken", async () => {
    const full = Buffer.alloc(MAX_PAGE_BYTES, 97);
    const over = Buffer.alloc(MAX_PAGE_BYTES + 1, 97);
    await expect(load(START, deps({ [START]: { body: full } }))).resolves.toHaveLength(MAX_PAGE_BYTES);
    await expect(load(START, deps({ [START]: { body: over } }))).rejects.toMatchObject({ kind: "size" });
    await expect(load(START, deps({ [START]: { encoding: "gzip", body: gzipSync(over) } }))).rejects.toMatchObject({ kind: "size" });
  });

  it("entpackt und beachtet den Zeichensatz aus Kopf oder Seite", async () => {
    await expect(load(START, deps({ [START]: { encoding: "br", body: brotliCompressSync("Käse") } }))).resolves.toBe("Käse");
    await expect(load(START, deps({ [START]: { type: "text/html; charset=ISO-8859-1", body: Buffer.from("Käse", "latin1") } }))).resolves.toBe("Käse");
    await expect(load(START, deps({ [START]: { type: "text/html", body: Buffer.from('<meta charset="windows-1252">Käse', "latin1") } }))).resolves.toContain("Käse");
    await expect(load(START, deps({ [START]: { type: "text/html; charset=quatsch", body: "Käse" } }))).resolves.toBe("Käse");
  });

  it("bricht nach dem Zeitlimit ab, auch wenn DNS, Verbindung oder Inhalt hängt", async () => {
    const never = <T>() => new Promise<T>(() => undefined);
    const signals: AbortSignal[] = [];
    const base = { ...deps({}), timeoutMs: 20 };
    await expect(load(START, { ...base, lookup: never })).rejects.toMatchObject({ kind: "timeout" });
    await expect(load(START, { ...base, request: (_u, _a, signal) => { signals.push(signal); return never(); } })).rejects.toMatchObject({ kind: "timeout" });
    expect(signals[0]?.aborted).toBe(true);
    await expect(load(START, { ...base, request: () => Promise.resolve({ ...respond({}), body: new Readable({ read: () => undefined }) }) })).rejects.toMatchObject({ kind: "timeout" });
  });

  it("meldet DNS- und Verbindungsfehler ohne Einzelheiten", async () => {
    const failure = () => Promise.reject(new Error("ENOTFOUND intern.example"));
    await expect(load(START, { ...deps({}), lookup: failure })).rejects.toMatchObject({ kind: "network", message: "network" });
  });
});

describe("requestPinned", () => {
  const dir = mkdtempSync(join(tmpdir(), "import-tls-"));
  let server: Server;
  let ca: Buffer;
  let port: number;
  const seen: { host: string | undefined; sni: string | false | null }[] = [];

  beforeAll(async () => {
    const [key, cert] = [join(dir, "key.pem"), join(dir, "cert.pem")];
    execFileSync("openssl", ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1", "-subj", "/CN=rezept.test", "-addext", "subjectAltName=DNS:rezept.test", "-keyout", key, "-out", cert], { stdio: "ignore" });
    ca = readFileSync(cert);
    server = createServer({ key: readFileSync(key), cert: ca }, (request, response) => {
      const { servername } = request.socket as unknown as { servername: string | false };
      seen.push({ host: request.headers.host, sni: servername });
      response.writeHead(200, { "content-type": "text/html" }).end("hallo");
    });
    await new Promise<void>((resolve) => { server.listen(0, "127.0.0.1", resolve); });
    port = (server.address() as AddressInfo).port;
  });
  afterAll(() => { server.close(); rmSync(dir, { recursive: true }); });

  const send = (host: string) =>
    requestPinned(new URL(`https://${host}:${port}/`), ["127.0.0.1"], AbortSignal.timeout(5_000), { ca });

  it("verbindet mit der vorgegebenen Adresse statt DNS zu fragen und behält Host und SNI", async () => {
    // „rezept.test“ gibt es in keinem DNS. Die Verbindung klappt nur über die feste Adresse.
    const response = await send("rezept.test");
    expect(Buffer.concat(await response.body.toArray() as Buffer[]).toString()).toBe("hallo");
    expect(seen.at(-1)).toEqual({ host: `rezept.test:${port}`, sni: "rezept.test" });
  });

  it("prüft das Zertifikat gegen den Hostnamen", async () => {
    await expect(send("andere.test")).rejects.toMatchObject({ code: "ERR_TLS_CERT_ALTNAME_INVALID" });
  });
});
