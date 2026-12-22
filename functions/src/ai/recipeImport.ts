import { getFirestore, type Firestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";

import type { Bucket } from "../lib/storage";
import { parseHttpsUrl } from "./addressGuard";
import { importError, invalidArgument } from "./errors";
import { fetchPage, PageError } from "./fetchPage";
import { deletePhotos, loadPhotos, readImagePaths } from "./importPhotos";
import { AiConfigError, createVertexModel, type AiModel, type ModelSource } from "./model";
import { pageContent } from "./pageContent";
import { parseModelResponse, type RecipeImportResponse } from "./schema";
import { consumeDailyQuota, resolveDailyLimit } from "./usage";

/** Seite oder Fotos laden und Modell zusammen, knapp unter den 60 Sekunden des Vertrags. */
export const TOTAL_TIMEOUT_MS = 55_000;

export interface RecipeImportDeps {
  createModel: () => AiModel;
  firestore: () => Firestore;
  bucket: () => Bucket;
  fetchPage: (url: URL) => Promise<string>;
  now: () => Date;
  timeoutMs: number;
  dailyLimit: () => number;
}

const defaultDeps: RecipeImportDeps = {
  createModel: () => createVertexModel(),
  firestore: () => getFirestore(),
  bucket: () => getStorage().bucket(),
  fetchPage: (url) => fetchPage(url),
  now: () => new Date(),
  timeoutMs: TOTAL_TIMEOUT_MS,
  dailyLimit: () => resolveDailyLimit(),
};

type ImportInput = { kind: "photos"; paths: string[] } | { kind: "link"; url: URL };

function readInput(data: unknown, uid: string): ImportInput {
  if (typeof data !== "object" || data === null) throw invalidArgument("Eingabe fehlt");
  const { imagePaths, url } = data as { imagePaths?: unknown; url?: unknown };
  const hasPhotos = imagePaths !== undefined && imagePaths !== null;
  const hasUrl = url !== undefined && url !== null;
  if (hasPhotos === hasUrl) throw invalidArgument("Genau eines von imagePaths und url angeben");
  if (hasPhotos) return { kind: "photos", paths: readImagePaths(imagePaths, uid) };
  const parsed = typeof url === "string" ? parseHttpsUrl(url.trim()) : null;
  if (parsed === null) throw invalidArgument("url muss eine https-Adresse sein");
  return { kind: "link", url: parsed };
}

class AiTimeoutError extends Error {}

async function withDeadline<T>(timeoutMs: number, run: (signal: AbortSignal) => Promise<T>): Promise<T> {
  const controller = new AbortController();
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      reject(new AiTimeoutError());
      controller.abort();
    }, timeoutMs);
  });
  try {
    return await Promise.race([run(controller.signal), timeout]);
  } finally {
    clearTimeout(timer);
  }
}

async function loadSource(input: ImportInput, deps: RecipeImportDeps): Promise<ModelSource> {
  if (input.kind === "photos") {
    return { kind: "photos", photos: await loadPhotos(deps.bucket(), input.paths) };
  }
  const content = pageContent(await deps.fetchPage(input.url));
  // Leere Seiten bauen ihren Inhalt erst im Browser auf; da hilft ein Screenshot.
  if (content === "") throw new PageError("type");
  return { kind: "page", content };
}

/** Art des Fehlers fürs Protokoll und die Meldung für die App. */
function classify(error: unknown): { kind: string; mapped: HttpsError } {
  if (error instanceof HttpsError) return { kind: error.code, mapped: error };
  if (error instanceof PageError) {
    return { kind: `page_${error.kind}`, mapped: importError("page_unreachable") };
  }
  if (error instanceof AiConfigError) return { kind: "config", mapped: importError("model") };
  if (error instanceof AiTimeoutError) return { kind: "timeout", mapped: importError("model") };
  return { kind: "unexpected", mapped: importError("model") };
}

async function runImport(
  uid: string,
  input: ImportInput,
  deps: RecipeImportDeps,
): Promise<RecipeImportResponse> {
  const model = deps.createModel();
  // Vor dem Abruf der Seite zählen: Das Limit begrenzt damit auch fremde Abrufe.
  await consumeDailyQuota(deps.firestore(), uid, deps.now(), deps.dailyLimit());

  const raw = await withDeadline(deps.timeoutMs, async (signal) => {
    const source = await loadSource(input, deps);
    signal.throwIfAborted();
    try {
      return await model.readRecipe(source, signal);
    } catch {
      throw importError("model");
    }
  });

  const parsed = parseModelResponse(raw);
  if (parsed.kind === "invalid") throw importError("model");
  if (parsed.kind === "none") throw importError("no_recipe");
  return { ...parsed.recipe, sourceUrl: input.kind === "link" ? input.url.href : null };
}

/** Fachlogik der Callable. Loggt nur Fehlerart und Dauer, nie Inhalte, Adressen oder UID. */
export async function handleRecipeImport(
  request: Pick<CallableRequest<unknown>, "auth" | "data">,
  deps: RecipeImportDeps = defaultDeps,
): Promise<RecipeImportResponse> {
  const uid = request.auth?.uid;
  if (uid === undefined) throw new HttpsError("unauthenticated", "Anmeldung erforderlich");
  const input = readInput(request.data, uid);
  const started = Date.now();

  try {
    const recipe = await runImport(uid, input, deps);
    logger.info("recipeImport: ok", { source: input.kind, durationMs: Date.now() - started });
    return recipe;
  } catch (error) {
    const { kind, mapped } = classify(error);
    logger.warn("recipeImport: fehlgeschlagen", {
      source: input.kind,
      kind,
      durationMs: Date.now() - started,
    });
    throw mapped;
  } finally {
    if (input.kind === "photos") {
      try {
        await deletePhotos(deps.bucket(), input.paths);
      } catch {
        // cleanupImages räumt nach einem Tag nach.
        logger.error("recipeImport: Importfotos nicht gelöscht", { kind: "delete" });
      }
    }
  }
}

export const recipeImport = onCall(
  { enforceAppCheck: true, timeoutSeconds: 90, memory: "512MiB", concurrency: 8 },
  (request) => handleRecipeImport(request),
);
