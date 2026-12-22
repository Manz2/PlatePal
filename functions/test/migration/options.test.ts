import { describe, expect, it } from "vitest";
import { readOptions } from "../../scripts/options";

const emulators = {
  FIREBASE_DATABASE_EMULATOR_HOST: "127.0.0.1:9000", FIRESTORE_EMULATOR_HOST: "127.0.0.1:8080",
  FIREBASE_STORAGE_EMULATOR_HOST: "127.0.0.1:9199",
};
const demo = ["--project", "demo-platepal"];
const real = ["--project", "platepal-manz"];

describe("Aufruf", () => {
  it("ist ohne --write ein Trockenlauf", () => {
    expect(readOptions(demo, emulators)).toMatchObject({ write: false, announce: false, checkAuth: false });
    expect(readOptions([...real, "--confirm", "platepal-manz"], {})).toMatchObject({ write: false, checkAuth: true });
  });

  it("rechnet Pfade ab dem Ordner des Aufrufs", () => {
    const options = readOptions([...demo, "--write", "--backup-dir", "b"], { ...emulators, INIT_CWD: "/start" });
    expect(options).toMatchObject({ write: true, backupDir: "/start/b" });
  });

  it.each([
    ["ohne Projekt", [], emulators],
    ["ohne Sicherung", [...demo, "--write"], emulators],
    ["demo ohne Emulator", demo, {}],
    ["demo mit fremdem Host", demo, { ...emulators, FIRESTORE_EMULATOR_HOST: "example.com:80" }],
    ["demo mit fremdem Auth-Host", demo, { ...emulators, FIREBASE_AUTH_EMULATOR_HOST: "example.com:80" }],
    ["echtes Projekt ohne Bestätigung", real, {}],
    ["echtes Projekt mit falscher Bestätigung", [...real, "--confirm", "anderes"], {}],
    ["echtes Projekt mit Emulator", [...real, "--confirm", "platepal-manz"], emulators],
    ["fremdes Projekt", ["--project", "anderes", "--confirm", "anderes"], {}],
    ["leere uid", [...demo, "--uid", ""], emulators],
    ["unbekannter Schalter", [...demo, "--force"], emulators],
  ])("lehnt ab: %s", (_, args, env) => {
    expect(() => readOptions(args, env)).toThrow();
  });
});
