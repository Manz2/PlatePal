import { getFirestore, type Firestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import * as logger from "firebase-functions/logger";
import { onSchedule } from "firebase-functions/v2/scheduler";

import type { Bucket, StorageFile } from "../lib/storage";

const DAY_MS = 24 * 60 * 60 * 1_000;
/** Handys laden Bilder teils vor dem Dokument hoch; so lange bleibt Neues unangetastet. */
export const FRESH_MS = 7 * DAY_MS;
/** Frist für „Rückgängig“ nach dem Löschen (ADR-0006). */
export const ORPHAN_MS = 30 * DAY_MS;
export const IMPORT_MS = DAY_MS;

export interface CleanupDeps {
  bucket: Bucket;
  firestore: Firestore;
  now: Date;
  pageSize?: number;
}

export interface CleanupReport {
  marked: number;
  unmarked: number;
  deleted: number;
  importsDeleted: number;
  failed: number;
}

interface Folder {
  path: string;
  uid: string;
  kind: "image" | "import";
  files: StorageFile[];
}

/** Bild und Vorschau (`x.jpg`, `x_thumb.jpg`) teilen sich einen Schlüssel. */
export function imageKey(path: string): string {
  return path.replace(/_thumb(?=\.[^./]+$)/, "");
}

/** Nur die Ordner aus dem Datenmodell. Alles andere fasst die Function nie an. */
export function parseFolder(path: string): Omit<Folder, "files"> | null {
  const match =
    /^(users\/([^/]+)\/(?:recipes\/[^/]+|profile|(imports)\/[^/]+))\/[^/]+$/.exec(path);
  if (match === null) return null;
  const [, folder = "", uid = "", imports] = match;
  return { path: folder, uid, kind: imports === undefined ? "image" : "import" };
}

/** Listet seitenweise und hält immer nur einen Ordner im Speicher. */
async function* listFolders(bucket: Bucket, pageSize: number): AsyncGenerator<Folder> {
  let current: Folder | null = null;
  let pageToken: string | undefined;
  do {
    const [files, next] = await bucket.getFiles({
      prefix: "users/",
      autoPaginate: false,
      maxResults: pageSize,
      ...(pageToken === undefined ? {} : { pageToken }),
    });
    for (const file of files) {
      const folder = parseFolder(file.name);
      if (folder === null) continue;
      if (current?.path !== folder.path) {
        if (current !== null) yield current;
        current = { ...folder, files: [] };
      }
      current.files.push(file);
    }
    pageToken = (next as { pageToken?: string } | null)?.pageToken;
  } while (pageToken !== undefined);
  if (current !== null) yield current;
}

function addImage(keys: Set<string>, image: unknown): void {
  if (typeof image !== "object" || image === null) return;
  const { path, thumbPath } = image as { path?: unknown; thumbPath?: unknown };
  for (const value of [path, thumbPath]) {
    if (typeof value === "string") keys.add(imageKey(value));
  }
}

/** Alle Bilder, die ein Konto in Profil und Rezepten verwendet. */
async function referencedKeys(firestore: Firestore, uid: string): Promise<Set<string>> {
  const user = firestore.collection("users").doc(uid);
  const [profile, recipes] = await Promise.all([
    user.get(),
    user.collection("recipes").select("cover", "attachments").get(),
  ]);
  const keys = new Set<string>();
  const photo: unknown = profile.get("photoPath");
  if (typeof photo === "string") keys.add(imageKey(photo));
  for (const recipe of recipes.docs) {
    addImage(keys, recipe.get("cover"));
    const attachments: unknown = recipe.get("attachments");
    if (Array.isArray(attachments)) attachments.forEach((image) => { addImage(keys, image); });
  }
  return keys;
}

const ageMs = (file: StorageFile, now: Date): number =>
  now.getTime() - Date.parse(String(file.metadata.timeCreated));

function orphanedAt(file: StorageFile): number | null {
  const value = Date.parse(String(file.metadata.metadata?.orphanedAt));
  return Number.isNaN(value) ? null : value;
}

type Action = { kind: "keep" } | { kind: "unmark" } | { kind: "delete" } | { kind: "mark"; at: number };

/** Entscheidet für Bild und Vorschau gemeinsam. */
function decide(files: StorageFile[], referenced: boolean, now: Date): Action {
  const marks = files.map(orphanedAt).filter((mark) => mark !== null);
  if (referenced) return marks.length > 0 ? { kind: "unmark" } : { kind: "keep" };
  if (!files.every((file) => ageMs(file, now) >= FRESH_MS)) return { kind: "keep" };
  if (marks.length === 0) return { kind: "mark", at: now.getTime() };
  const since = Math.min(...marks);
  if (now.getTime() - since >= ORPHAN_MS) return { kind: "delete" };
  return marks.length < files.length ? { kind: "mark", at: since } : { kind: "keep" };
}

async function cleanImages(
  files: StorageFile[],
  referenced: boolean,
  now: Date,
  report: CleanupReport,
): Promise<void> {
  const action = decide(files, referenced, now);
  for (const file of files) {
    if (action.kind === "delete") {
      await file.delete({ ignoreNotFound: true });
      report.deleted += 1;
    } else if (action.kind === "unmark" && orphanedAt(file) !== null) {
      await file.setMetadata({ metadata: { orphanedAt: null } });
      report.unmarked += 1;
    } else if (action.kind === "mark" && orphanedAt(file) === null) {
      await file.setMetadata({ metadata: { orphanedAt: new Date(action.at).toISOString() } });
      report.marked += 1;
    }
  }
}

export async function runCleanup({
  bucket,
  firestore,
  now,
  pageSize = 500,
}: CleanupDeps): Promise<CleanupReport> {
  const report: CleanupReport = { marked: 0, unmarked: 0, deleted: 0, importsDeleted: 0, failed: 0 };
  let account: { uid: string; keys: Promise<Set<string>> } | undefined;

  for await (const folder of listFolders(bucket, pageSize)) {
    try {
      if (folder.kind === "import") {
        for (const file of folder.files) {
          // Umgekehrt formuliert, damit ein unbekanntes Alter (NaN) nichts löscht.
          if (!(ageMs(file, now) >= IMPORT_MS)) continue;
          await file.delete({ ignoreNotFound: true });
          report.importsDeleted += 1;
        }
        continue;
      }
      if (account?.uid !== folder.uid) {
        account = { uid: folder.uid, keys: referencedKeys(firestore, folder.uid) };
      }
      // Scheitert das Lesen, gilt nichts als verwaist: Der Ordner wird übersprungen.
      const keys = await account.keys;
      const groups = new Map<string, StorageFile[]>();
      for (const file of folder.files) {
        const key = imageKey(file.name);
        groups.set(key, [...(groups.get(key) ?? []), file]);
      }
      for (const [key, files] of groups) await cleanImages(files, keys.has(key), now, report);
    } catch {
      report.failed += 1;
    }
  }
  return report;
}

export const cleanupImages = onSchedule(
  { schedule: "every day 03:30", timeZone: "Europe/Berlin", timeoutSeconds: 1_800, memory: "512MiB" },
  async () => {
    const report = await runCleanup({
      bucket: getStorage().bucket(),
      firestore: getFirestore(),
      now: new Date(),
    });
    logger.info("cleanupImages: fertig", report);
    if (report.failed > 0) logger.error("cleanupImages: Ordner übersprungen", { failed: report.failed });
  },
);
