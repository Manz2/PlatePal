import { resolve } from "node:path";
import { parseArgs } from "node:util";

export const prod = {
  projectId: "platepal-manz",
  databaseURL: "https://platepal-manz-default-rtdb.europe-west1.firebasedatabase.app",
  bucket: "platepal-manz.appspot.com",
};
/** Buckets in alten Bildadressen. Gelesen wird immer aus dem Bucket des Zielprojekts. */
const legacyBuckets = [prod.bucket, "platepal-60ea4.appspot.com"];

export const usage = `Aufruf: npm run migrate:rtdb -- --project <demo-*|${prod.projectId}> [Optionen]
  (ohne --write)       Trockenlauf: liest nur und meldet, was geschrieben würde
  --write              schreibt nach Firestore und Storage, verlangt --backup-dir
  --backup-dir <dir>   Ordner für die Sicherung der Realtime Database
  --confirm <projekt>  Pflicht beim echten Projekt, wiederholt dessen Namen
  --uid <uid>          nur dieses Konto
  --announce           legt danach das Hinweis-Rezept in den alten Konten an
  --report <datei>     Ort des Berichts, sonst Sicherungsordner oder local-backups`;

export interface Options {
  projectId: string;
  databaseURL: string;
  bucket: string;
  legacyBuckets: string[];
  write: boolean;
  announce: boolean;
  checkAuth: boolean;
  uid?: string;
  backupDir?: string;
  report?: string;
}

const local = /^(127\.0\.0\.1|localhost):\d+$/;

/** Prüft Argumente und Umgebung. Wirft, bevor irgendeine Verbindung entsteht. */
export function readOptions(args: string[], env: NodeJS.ProcessEnv): Options {
  const { values } = parseArgs({
    args, strict: true, allowPositionals: false,
    options: {
      project: { type: "string" }, confirm: { type: "string" }, uid: { type: "string" },
      "backup-dir": { type: "string" }, report: { type: "string" },
      write: { type: "boolean", default: false }, announce: { type: "boolean", default: false },
    },
  });
  const projectId = values.project;
  if (!projectId) throw new Error("--project fehlt");
  for (const [flag, value] of Object.entries(values)) {
    if (value === "") throw new Error(`--${flag} ist leer`);
  }

  const required = [env.FIREBASE_DATABASE_EMULATOR_HOST, env.FIRESTORE_EMULATOR_HOST, env.FIREBASE_STORAGE_EMULATOR_HOST];
  const auth = env.FIREBASE_AUTH_EMULATOR_HOST;
  const emulator = /^demo-[a-z0-9-]+$/.test(projectId);
  if (emulator) {
    if (!required.every(host => host && local.test(host)) || (auth && !local.test(auth))
      || (env.STORAGE_EMULATOR_HOST && !local.test(env.STORAGE_EMULATOR_HOST.replace(/^https?:\/\//, "")))) {
      throw new Error("Ein demo-Projekt braucht die lokalen Emulatoren für Database, Firestore und Storage");
    }
  } else {
    if (projectId !== prod.projectId) throw new Error("Unbekanntes Projekt");
    if ([...required, auth, env.STORAGE_EMULATOR_HOST].some(host => host)) {
      throw new Error("Beim echten Projekt darf keine Emulator-Variable gesetzt sein");
    }
    if (values.confirm !== projectId) throw new Error(`Das echte Projekt braucht --confirm ${projectId}`);
  }
  if (values.write && !values["backup-dir"]) throw new Error("--write braucht --backup-dir");

  // npm wechselt nach functions/. Pfade gelten ab dem Ordner des Aufrufs.
  const base = env.INIT_CWD ?? process.cwd();
  const bucket = emulator ? `${projectId}.appspot.com` : prod.bucket;
  return {
    projectId, bucket, legacyBuckets: [...new Set([bucket, ...legacyBuckets])],
    databaseURL: emulator ? `https://${projectId}.firebaseio.com` : prod.databaseURL,
    write: values.write, announce: values.announce,
    checkAuth: !emulator || Boolean(auth),
    ...(values.uid ? { uid: values.uid } : {}),
    ...(values["backup-dir"] ? { backupDir: resolve(base, values["backup-dir"]) } : {}),
    ...(values.report ? { report: resolve(base, values.report) } : {}),
  };
}
