import type { Firestore } from "firebase-admin/firestore";
import { describe, expect, it, vi } from "vitest";

import { imageKey, parseFolder, runCleanup } from "../../src/images/cleanupImages";
import type { Bucket } from "../../src/lib/storage";

describe("parseFolder", () => {
  it.each([
    ["users/u/recipes/r/a.jpg", { path: "users/u/recipes/r", uid: "u", kind: "image" }],
    ["users/u/profile/a.jpg", { path: "users/u/profile", uid: "u", kind: "image" }],
    ["users/u/imports/i/0.jpg", { path: "users/u/imports/i", uid: "u", kind: "import" }],
  ])("ordnet %s ein", (path, expected) => { expect(parseFolder(path)).toEqual(expected); });

  it.each(["alt.jpg", "users/u/a.jpg", "users/u/recipes/a.jpg", "users/u/recipes/r/tief/a.jpg", "users/u/anderes/r/a.jpg", "x/users/u/profile/a.jpg"])(
    "lässt %s in Ruhe", (path) => { expect(parseFolder(path)).toBeNull(); },
  );
});

it("Bild und Vorschau haben denselben Schlüssel", () => {
  expect(imageKey("users/u/recipes/r/a_thumb.jpg")).toBe(imageKey("users/u/recipes/r/a.jpg"));
  expect(imageKey("users/u_thumb.x/recipes/r/a.jpg")).toBe("users/u_thumb.x/recipes/r/a.jpg");
});

it("fasst nichts an, wenn die Rezepte nicht lesbar sind", async () => {
  const setMetadata = vi.fn();
  const remove = vi.fn();
  const file = { name: "users/u/recipes/r/a.jpg", metadata: { timeCreated: "2020-01-01T00:00:00Z", metadata: { orphanedAt: "2020-02-01T00:00:00Z" } }, setMetadata, delete: remove };
  const bucket = { getFiles: () => Promise.resolve([[file], null]) } as unknown as Bucket;
  const failing = { get: () => Promise.reject(new Error("offline")), select: () => failing };
  const firestore = { collection: () => ({ doc: () => ({ ...failing, collection: () => failing }) }) } as unknown as Firestore;
  const report = await runCleanup({ bucket, firestore, now: new Date() });
  expect(report).toMatchObject({ failed: 1, deleted: 0, marked: 0 });
  expect(remove).not.toHaveBeenCalled();
  expect(setMetadata).not.toHaveBeenCalled();
});

it("löscht kein Importfoto, dessen Alter unbekannt ist", async () => {
  const remove = vi.fn();
  const file = { name: "users/u/imports/i/0.jpg", metadata: {}, delete: remove };
  const bucket = { getFiles: () => Promise.resolve([[file], null]) } as unknown as Bucket;
  const report = await runCleanup({ bucket, firestore: {} as unknown as Firestore, now: new Date() });
  expect(report).toMatchObject({ importsDeleted: 0, failed: 0 });
  expect(remove).not.toHaveBeenCalled();
});
