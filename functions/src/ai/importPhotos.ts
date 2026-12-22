import type { Bucket } from "../lib/storage";
import { invalidArgument } from "./errors";
import type { Photo } from "./model";

export const MAX_PHOTOS = 5;
/** Vertex AI nimmt höchstens 20 MB je Anfrage an, Base64 braucht ein Drittel mehr. */
export const MAX_TOTAL_BYTES = 14 * 1024 * 1024;
const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"];

/**
 * Nur eigene Importfotos: genau `users/{uid}/imports/{importId}/{n}.jpg`, alle
 * aus demselben Import. Die Function liest und löscht mit Adminrechten, deshalb
 * ersetzt diese Prüfung die Storage-Regeln.
 */
export function readImagePaths(value: unknown, uid: string): string[] {
  if (!Array.isArray(value) || value.length === 0 || value.length > MAX_PHOTOS) {
    throw invalidArgument(`imagePaths braucht 1 bis ${MAX_PHOTOS} Einträge`);
  }
  const imports = new Set<string>();
  const paths = value.map((path: unknown) => {
    const parts = typeof path === "string" ? path.split("/") : [];
    const [root, owner, folder, importId, file] = parts;
    if (
      parts.length !== 5 ||
      root !== "users" ||
      owner !== uid ||
      folder !== "imports" ||
      !/^[\w-]{1,64}$/.test(importId ?? "") ||
      !/^\d{1,2}\.jpg$/.test(file ?? "")
    ) {
      throw invalidArgument("imagePaths enthält einen ungültigen Pfad");
    }
    imports.add(importId ?? "");
    return path as string;
  });
  if (imports.size !== 1 || new Set(paths).size !== paths.length) {
    throw invalidArgument("imagePaths muss aus verschiedenen Fotos eines Imports bestehen");
  }
  return paths;
}

/** Liest die Fotos nacheinander und prüft Größe und Typ vor dem Herunterladen. */
export async function loadPhotos(bucket: Bucket, paths: string[]): Promise<Photo[]> {
  const files = paths.map((path) => bucket.file(path));
  const types: string[] = [];
  let total = 0;
  for (const file of files) {
    const [exists] = await file.exists();
    if (!exists) throw invalidArgument("Ein Foto fehlt");
    const [metadata] = await file.getMetadata();
    total += Number(metadata.size);
    if (!IMAGE_TYPES.includes(metadata.contentType ?? "")) throw invalidArgument("Kein Bild");
    if (!(total > 0 && total <= MAX_TOTAL_BYTES)) throw invalidArgument("Die Fotos sind zu groß");
    types.push(metadata.contentType ?? "");
  }
  const photos: Photo[] = [];
  for (const [index, file] of files.entries()) {
    const [data] = await file.download();
    photos.push({ data, mimeType: types[index] ?? "image/jpeg" });
  }
  return photos;
}

/** Löscht alle genannten Fotos. Schon fehlende stören nicht. */
export async function deletePhotos(bucket: Bucket, paths: string[]): Promise<void> {
  const results = await Promise.allSettled(
    paths.map((path) => bucket.file(path).delete({ ignoreNotFound: true })),
  );
  if (results.some(({ status }) => status === "rejected")) throw new Error("delete");
}
