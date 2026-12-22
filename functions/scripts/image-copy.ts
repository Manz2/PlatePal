import { createHash } from "node:crypto";
import type { getStorage } from "firebase-admin/storage";
import sharp from "sharp";

type Bucket = ReturnType<ReturnType<typeof getStorage>["bucket"]>;

export interface ImagePair {
  path: string;
  thumbPath: string | null;
}
export type CopyResult =
  | { status: "copied" | "present"; image: ImagePair }
  | { status: "missing" | "unreadable"; detail?: string };

/** Verkleinert auf eine Kantenlänge, dreht nach EXIF und entfernt alle Metadaten. */
export async function resizeJpeg(content: Buffer, edge: number): Promise<Buffer> {
  return sharp(content, { failOn: "none" })
    .rotate()
    .resize({ width: edge, height: edge, fit: "inside", withoutEnlargement: true })
    .flatten({ background: "#ffffff" })
    .jpeg({ quality: 85 })
    .toBuffer();
}

/** Feste Bild-ID aus Rolle und altem Pfad, damit Titelbild und Anhang eigene Dateien haben. */
export function imageId(role: string, source: string): string {
  return createHash("sha256").update(`${role}|${source}`).digest("hex").slice(0, 32);
}

async function generation(bucket: Bucket, path: string, field: "generation" | "source") {
  try {
    const [metadata] = await bucket.file(path).getMetadata();
    const value = field === "generation" ? metadata.generation : metadata.metadata?.sourceGeneration;
    return value === undefined || value === null ? "" : String(value);
  } catch (error) {
    if ((error as { code?: unknown }).code === 404) return;
    throw error;
  }
}

export interface CopyRequest {
  source: string;
  /** Zielpfad ohne Endung. */
  target: string;
  edge: number;
  thumb: boolean;
  write: boolean;
}

/**
 * Kopiert ein altes Bild verkleinert an seinen neuen Platz; das Original bleibt.
 * Im Trockenlauf wird es gelesen und umgerechnet, aber nicht gespeichert.
 * Netzfehler werden geworfen, damit ein Bild nie versehentlich als fehlend gilt.
 */
export async function copyImage(bucket: Bucket, request: CopyRequest): Promise<CopyResult> {
  const image = {
    path: `${request.target}.jpg`, thumbPath: request.thumb ? `${request.target}_thumb.jpg` : null,
  };
  const targets = [image.path, ...(image.thumbPath ? [image.thumbPath] : [])];
  const [origin, ...copies] = await Promise.all([
    generation(bucket, request.source, "generation"),
    ...targets.map(path => generation(bucket, path, "source")),
  ]);
  // Fehlt das Original inzwischen, bleibt eine frühere Kopie gültig.
  if (copies.every(copy => copy !== undefined && (origin === undefined || copy === origin))) {
    return { status: "present", image };
  }
  if (origin === undefined) return { status: "missing" };

  const [content] = await bucket.file(request.source).download();
  let files: [string, Buffer][];
  try {
    files = [[image.path, await resizeJpeg(content, request.edge)]];
    if (image.thumbPath) files.push([image.thumbPath, await resizeJpeg(content, 400)]);
  } catch {
    return { status: "unreadable", detail: `${content.length} Bytes` };
  }
  if (request.write) {
    for (const [path, data] of files) {
      await bucket.file(path).save(data, {
        resumable: false, contentType: "image/jpeg", metadata: { metadata: { sourceGeneration: origin } },
      });
    }
  }
  return { status: "copied", image };
}

export type { Bucket };
