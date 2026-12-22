import {
  createPartFromBase64,
  createPartFromText,
  GoogleGenAI,
  ThinkingLevel,
  type Part,
} from "@google/genai";

import { buildPagePrompt, buildPhotoPrompt, RESPONSE_SCHEMA, SYSTEM_INSTRUCTION } from "./prompt";

export interface Photo {
  data: Buffer;
  mimeType: string;
}

export type ModelSource = { kind: "photos"; photos: Photo[] } | { kind: "page"; content: string };

/** Kleine Schnittstelle zum Modell, damit Tests einen Fake einsetzen können. */
export interface AiModel {
  /** Liefert die rohe, noch ungeprüfte JSON-Antwort des Modells. */
  readRecipe(source: ModelSource, signal: AbortSignal): Promise<unknown>;
}

export class AiConfigError extends Error {}
export class AiModelError extends Error {}

export const DEFAULT_MODEL = "gemini-3.8-flash";
export const DEFAULT_LOCATION = "global";
export const DEFAULT_THINKING_LEVEL = ThinkingLevel.LOW;
const MAX_OUTPUT_TOKENS = 16_384;

/** Gemini 3 „denkt“ sonst lange. Nicht jedes Modell kennt jede Stufe. */
export function resolveThinkingLevel(env: NodeJS.ProcessEnv): ThinkingLevel {
  const raw = env.AI_THINKING_LEVEL?.trim().toUpperCase();
  if (!raw) return DEFAULT_THINKING_LEVEL;
  if (!Object.hasOwn(ThinkingLevel, raw)) {
    throw new AiConfigError(`AI_THINKING_LEVEL unbekannt: ${raw}`);
  }
  return ThinkingLevel[raw as keyof typeof ThinkingLevel];
}

/**
 * Das Vertex-SDK findet die Projekt-ID in Cloud Run nicht selbst, sie muss mit.
 * Die Functions-Laufzeit setzt GCLOUD_PROJECT; FIREBASE_CONFIG dient als Rückfall.
 */
export function resolveProject(env: NodeJS.ProcessEnv): string | undefined {
  const direct = (env.GOOGLE_CLOUD_PROJECT ?? env.GCLOUD_PROJECT)?.trim();
  if (direct) return direct;
  try {
    const config = JSON.parse(env.FIREBASE_CONFIG ?? "") as { projectId?: unknown };
    return typeof config.projectId === "string" && config.projectId ? config.projectId : undefined;
  } catch {
    return undefined;
  }
}

export function buildParts(source: ModelSource): Part[] {
  if (source.kind === "page") return [createPartFromText(buildPagePrompt(source.content))];
  return [
    ...source.photos.map(({ data, mimeType }) =>
      createPartFromBase64(data.toString("base64"), mimeType),
    ),
    createPartFromText(buildPhotoPrompt(source.photos.length)),
  ];
}

/** Gemini über Vertex AI mit dem Dienstkonto der Function (kein API-Key). */
export function createVertexModel(env: NodeJS.ProcessEnv = process.env): AiModel {
  const project = resolveProject(env);
  if (!project) {
    throw new AiConfigError("Projekt-ID fehlt (GOOGLE_CLOUD_PROJECT bzw. GCLOUD_PROJECT)");
  }
  const model = env.AI_MODEL?.trim() || DEFAULT_MODEL;
  const thinkingLevel = resolveThinkingLevel(env);
  const client = new GoogleGenAI({
    vertexai: true,
    project,
    location: env.AI_LOCATION?.trim() || DEFAULT_LOCATION,
    httpOptions: { retryOptions: { attempts: 2 } },
  });
  return {
    async readRecipe(source, signal) {
      try {
        const response = await client.models.generateContent({
          model,
          contents: [{ role: "user", parts: buildParts(source) }],
          config: {
            systemInstruction: SYSTEM_INSTRUCTION,
            responseMimeType: "application/json",
            responseSchema: RESPONSE_SCHEMA,
            temperature: 0.1,
            maxOutputTokens: MAX_OUTPUT_TOKENS,
            thinkingConfig: { thinkingLevel },
            abortSignal: signal,
          },
        });
        return JSON.parse(response.text ?? "") as unknown;
      } catch (error) {
        if (signal.aborted) throw error;
        // Nur die Fehlerart: Meldungen können Teile der Quelle enthalten.
        throw new AiModelError(error instanceof Error ? error.name : "unknown");
      }
    },
  };
}
