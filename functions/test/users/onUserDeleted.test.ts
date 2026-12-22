import functionsTest from "firebase-functions-test";
import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";

import { deleteUserData, onUserDeleted } from "../../src/users/onUserDeleted";

const options: { databaseURL?: string } = {};
const { recursiveDelete, deleteFiles, remove, findMarkers } = vi.hoisted(() => ({
  recursiveDelete: vi.fn<(path: string) => Promise<void>>(),
  deleteFiles: vi.fn<(query: { prefix: string; force: boolean }) => Promise<void>>(),
  remove: vi.fn<(path: string) => Promise<void>>(),
  findMarkers: vi.fn<(query: string) => Promise<{ docs: [] }>>(),
}));
vi.mock("firebase-admin/app", () => ({ getApp: () => ({ options }) }));
vi.mock("firebase-admin/firestore", () => ({
  getFirestore: () => ({
    collection: (collection: string) => ({
      doc: (uid: string) => `${collection}/${uid}`,
      where: (...query: string[]) => ({ get: () => findMarkers([collection, ...query].join(" ")) }),
    }),
    bulkWriter: () => ({ delete: vi.fn(), close: () => Promise.resolve() }),
    recursiveDelete,
  }),
}));
vi.mock("firebase-admin/storage", () => ({ getStorage: () => ({ bucket: () => ({ deleteFiles }) }) }));
vi.mock("firebase-admin/database", () => ({
  getDatabase: () => ({
    ref: (collection: string) => ({ child: (uid: string) => ({ remove: () => remove(`${collection}/${uid}`) }) }),
  }),
}));

describe("onUserDeleted", () => {
  const testEnv = functionsTest();
  const user = testEnv.auth.makeUserRecord({ uid: "deleted-user" });
  afterAll(() => { testEnv.cleanup(); });
  beforeEach(() => {
    options.databaseURL = "https://demo.example";
    for (const operation of [recursiveDelete, deleteFiles, remove]) operation.mockResolvedValue(undefined);
    findMarkers.mockResolvedValue({ docs: [] });
  });

  it("läuft in europe-west3 und löscht nur den Zweig dieses Kontos in allen Speichern", async () => {
    expect(onUserDeleted.__trigger.regions).toEqual(["europe-west3"]);
    await onUserDeleted.run(user, undefined);
    expect(recursiveDelete).toHaveBeenCalledExactlyOnceWith("users/deleted-user");
    expect(deleteFiles).toHaveBeenCalledExactlyOnceWith({ prefix: "users/deleted-user/", force: true });
    expect(remove).toHaveBeenCalledExactlyOnceWith("users/deleted-user");
    expect(findMarkers).toHaveBeenCalledExactlyOnceWith("_rtdbMigration uid == deleted-user");
  });

  it("lässt die Realtime Database weg, wenn es keine gibt", async () => {
    delete options.databaseURL;
    await onUserDeleted.run(user, undefined);
    expect(remove).not.toHaveBeenCalled();
    expect(deleteFiles).toHaveBeenCalledOnce();
  });

  it.each([recursiveDelete, deleteFiles, remove])("führt trotz eines Fehlers alle Schritte aus und meldet ihn für den nächsten Versuch", async (failing) => {
    failing.mockRejectedValueOnce(new Error("vorübergehend"));
    await expect(onUserDeleted.run(user, undefined)).rejects.toThrow("User data deletion failed");
    await onUserDeleted.run(user, undefined);
    for (const operation of [recursiveDelete, deleteFiles, remove]) expect(operation).toHaveBeenCalledTimes(2);
  });

  it.each(["", "a/b"])("weist die UID %j ab, statt zu viel zu löschen", async (uid) => {
    await expect(deleteUserData(uid)).rejects.toThrow();
    expect(deleteFiles).not.toHaveBeenCalled();
  });
});
