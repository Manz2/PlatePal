import type { Firestore } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { HttpsError } from "firebase-functions/v2/https";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { PageError } from "../../src/ai/fetchPage";
import { AiConfigError, AiModelError, type AiModel } from "../../src/ai/model";
import { handleRecipeImport, type RecipeImportDeps } from "../../src/ai/recipeImport";
import type { Bucket } from "../../src/lib/storage";

vi.mock("firebase-functions/logger", () => ({ info: vi.fn(), error: vi.fn(), warn: vi.fn() }));

const recipe = {
  title: "Pfannkuchen",
  description: "",
  servings: 4,
  totalMinutes: 30,
  ingredients: [{ name: "Mehl", quantity: 250, unit: "g", rawAmount: "250 g", uncertain: false }],
  steps: [{ text: "Alles verrühren.", uncertain: true }],
  diets: ["vegetarian"],
};
const answer = { isRecipe: true, ...recipe };
const PHOTO = "users/user-1/imports/abc/0.jpg";
const PHOTO_2 = "users/user-1/imports/abc/1.jpg";
const USAGE = "users/user-1/aiUsage/2026-12-06";
const LINK = "https://example.com/rezept";

let counts: Map<string, number>;
let files: Map<string, { size: number; contentType: string }>;
let readRecipe: ReturnType<typeof vi.fn<AiModel["readRecipe"]>>;
let fetchPage: ReturnType<typeof vi.fn<RecipeImportDeps["fetchPage"]>>;
let failDelete: boolean;

beforeEach(() => {
  counts = new Map();
  files = new Map([PHOTO, PHOTO_2].map((path) => [path, { size: 1_000, contentType: "image/jpeg" }]));
  readRecipe = vi.fn<AiModel["readRecipe"]>().mockResolvedValue(answer);
  fetchPage = vi.fn<RecipeImportDeps["fetchPage"]>().mockResolvedValue("<p>250 g Mehl</p>");
  failDelete = false;
});

const fakeBucket = () => ({
  file: (path: string) => ({
    exists: () => Promise.resolve([files.has(path)]),
    getMetadata: () => Promise.resolve([files.get(path)]),
    download: () => Promise.resolve([Buffer.from(path)]),
    delete: () => {
      if (failDelete) return Promise.reject(new Error("storage"));
      files.delete(path);
      return Promise.resolve();
    },
  }),
}) as unknown as Bucket;

function fakeFirestore(): Firestore {
  const docRef = (path: string): unknown => ({
    path,
    collection: (name: string) => ({ doc: (id: string) => docRef(`${path}/${name}/${id}`) }),
  });
  return {
    collection: (name: string) => ({ doc: (id: string) => docRef(`${name}/${id}`) }),
    runTransaction: async (fn: (t: unknown) => Promise<void>) => {
      await fn({
        get: ({ path }: { path: string }) => Promise.resolve({ exists: counts.has(path), get: () => counts.get(path) }),
        set: ({ path }: { path: string }, data: { count: number }) => { counts.set(path, data.count); },
      });
    },
  } as unknown as Firestore;
}

const call = (data: unknown, overrides: Partial<RecipeImportDeps> = {}, uid: string | null = "user-1") =>
  handleRecipeImport({ auth: uid === null ? undefined : ({ uid, token: {} } as never), data }, {
    createModel: () => ({ readRecipe }),
    firestore: fakeFirestore,
    bucket: fakeBucket,
    fetchPage,
    now: () => new Date("2026-12-06T10:00:00Z"),
    timeoutMs: 50,
    dailyLimit: () => 3,
    ...overrides,
  });

async function errorOf(promise: Promise<unknown>) {
  try { await promise; } catch (error) {
    if (!(error instanceof HttpsError)) throw error;
    const reason = (error.details as { reason?: string } | undefined)?.reason;
    return reason === undefined ? error.code : `${error.code}/${reason}`;
  }
  return "ok";
}

describe("Eingabe", () => {
  it("verlangt eine Anmeldung und lässt Fotos dann liegen", async () => {
    expect(await errorOf(call({ imagePaths: [PHOTO] }, {}, null))).toBe("unauthenticated");
    expect(files.has(PHOTO)).toBe(true);
  });

  it.each([
    undefined, null, "x", {}, { url: null }, { imagePaths: [PHOTO], url: LINK }, { imagePaths: [] }, { imagePaths: PHOTO },
    { url: 7 }, { url: "" }, { url: "http://example.com" }, { url: "https://example.com:8443" },
    { imagePaths: [0, 1, 2, 3, 4, 5].map((n) => `users/user-1/imports/abc/${n}.jpg`) },
    { imagePaths: [PHOTO, PHOTO] }, { imagePaths: [PHOTO, "users/user-1/imports/xyz/1.jpg"] }, { imagePaths: [PHOTO, 7] },
  ])("weist %j ab, ohne zu zählen", async (data) => {
    expect(await errorOf(call(data))).toBe("invalid-argument");
    expect(counts.size).toBe(0);
    expect(readRecipe).not.toHaveBeenCalled();
  });

  it.each([
    "users/user-2/imports/abc/0.jpg", "users/user-1/recipes/abc/0.jpg", "users/user-1/profile/0.jpg", "/users/user-1/imports/abc/0.jpg",
    "users/user-1/imports/../../user-2/imports/abc/0.jpg", "users/user-1/imports/../0.jpg", "users/user-1/imports/abc/0.jpg/x",
    "users/user-1/imports/abc/0.png", "users/user-1/imports/abc/0.jpg\n", "users/user-1/imports//0.jpg", "gs://b/users/user-1/imports/abc/0.jpg",
    "users/user-1x/imports/abc/0.jpg", "",
  ])("fasst den fremden oder falschen Pfad %j nicht an", async (path) => {
    files.set(path, { size: 1, contentType: "image/jpeg" });
    expect(await errorOf(call({ imagePaths: [path] }))).toBe("invalid-argument");
    expect(files.has(path)).toBe(true);
  });

  it("weist fehlende, zu große und falsche Dateien ab und räumt sie weg", async () => {
    expect(await errorOf(call({ imagePaths: ["users/user-1/imports/abc/9.jpg"] }))).toBe("invalid-argument");
    files.set(PHOTO, { size: 15 * 1024 * 1024, contentType: "image/jpeg" });
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe("invalid-argument");
    files.set(PHOTO, { size: 10, contentType: "text/html" });
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe("invalid-argument");
    expect(files.has(PHOTO)).toBe(false);
    expect(readRecipe).not.toHaveBeenCalled();
  });
});

describe("Ablauf", () => {
  it("liest mehrere Fotos in Reihenfolge und löscht sie danach", async () => {
    expect(await call({ imagePaths: [PHOTO, PHOTO_2] })).toEqual({ ...recipe, sourceUrl: null });
    expect(readRecipe.mock.calls[0]?.[0]).toEqual({
      kind: "photos",
      photos: [PHOTO, PHOTO_2].map((path) => ({ data: Buffer.from(path), mimeType: "image/jpeg" })),
    });
    expect(files.size).toBe(0);
  });

  it("liest einen Link und nennt ihn als Quelle, auch wenn das Modell etwas anderes behauptet", async () => {
    readRecipe.mockResolvedValue({ ...answer, sourceUrl: "https://boese.example" });
    expect(await call({ url: ` ${LINK}#top ` })).toEqual({ ...recipe, sourceUrl: LINK });
    expect(readRecipe.mock.calls[0]?.[0]).toEqual({ kind: "page", content: "250 g Mehl" });
  });

  it("zählt vor dem Modellaufruf und ruft nach dem Limit weder Seite noch Modell ab", async () => {
    readRecipe.mockImplementation(() => {
      expect(counts.get(USAGE)).toBeGreaterThan(0);
      return Promise.resolve(answer);
    });
    for (let i = 0; i < 3; i += 1) expect(await errorOf(call({ url: LINK }))).toBe("ok");
    expect(await errorOf(call({ url: LINK }))).toBe("resource-exhausted/quota");
    expect(readRecipe).toHaveBeenCalledTimes(3);
    expect(fetchPage).toHaveBeenCalledTimes(3);
    expect(counts.get(USAGE)).toBe(3);
  });
});

describe("Fehler laut Vertrag", () => {
  it.each([
    ["kein Rezept", () => readRecipe.mockResolvedValue({ isRecipe: false }), "not-found/no_recipe"],
    ["Antwort außerhalb des Schemas", () => readRecipe.mockResolvedValue({ foo: 1 }), "unavailable/model"],
    ["Modellfehler", () => readRecipe.mockRejectedValue(new AiModelError("ApiError")), "unavailable/model"],
  ])("%s, die Fotos sind trotzdem weg", async (_label, prepare, expected) => {
    prepare();
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe(expected);
    expect(files.has(PHOTO)).toBe(false);
  });

  it("löscht die Fotos auch beim Tageslimit", async () => {
    counts.set(USAGE, 3);
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe("resource-exhausted/quota");
    expect(files.has(PHOTO)).toBe(false);
  });

  it("bricht das Modell bei Zeitüberschreitung ab", async () => {
    let aborted = false;
    readRecipe.mockImplementation((_source, signal) => new Promise(() => {
      signal.addEventListener("abort", () => { aborted = true; });
    }));
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe("unavailable/model");
    expect(aborted).toBe(true);
    expect(files.has(PHOTO)).toBe(false);
  });

  it.each(["blocked", "status", "timeout", "size"] as const)("verrät bei Seitenfehler „%s“ den Grund nicht", async (kind) => {
    fetchPage.mockRejectedValue(new PageError(kind));
    const error: unknown = await call({ url: LINK }).catch((e: unknown) => e);
    expect(JSON.parse(JSON.stringify(error))).toEqual({
      status: "FAILED_PRECONDITION",
      message: "Die Seite lässt sich nicht abrufen",
      details: { reason: "page_unreachable" },
    });
  });

  it("behandelt eine Seite ohne Text wie eine gesperrte", async () => {
    fetchPage.mockResolvedValue("<script>app()</script>");
    expect(await errorOf(call({ url: LINK }))).toBe("failed-precondition/page_unreachable");
    expect(readRecipe).not.toHaveBeenCalled();
  });

  it("meldet falsche Konfiguration, ohne zu zählen", async () => {
    expect(await errorOf(call({ url: LINK }, { createModel: () => { throw new AiConfigError("x"); } }))).toBe("unavailable/model");
    expect(counts.size).toBe(0);
    expect(logger.warn).toHaveBeenCalledWith(expect.any(String), expect.objectContaining({ kind: "config" }));
  });

  it("liefert das Rezept auch, wenn das Löschen scheitert, und protokolliert es", async () => {
    failDelete = true;
    expect(await errorOf(call({ imagePaths: [PHOTO] }))).toBe("ok");
    expect(logger.error).toHaveBeenCalledOnce();
  });
});

it("protokolliert weder Inhalte noch Adressen noch UID", async () => {
  await call({ url: LINK });
  readRecipe.mockRejectedValue(new Error("Mehl"));
  await errorOf(call({ url: LINK }));
  await errorOf(call({ imagePaths: [PHOTO] }));
  const logged = JSON.stringify([logger.info, logger.warn, logger.error].map((fn) => vi.mocked(fn).mock.calls));
  for (const secret of ["user-1", "example.com", "Mehl", "Pfannkuchen", "imports/"]) expect(logged).not.toContain(secret);
  expect(logged).toContain("durationMs");
});
