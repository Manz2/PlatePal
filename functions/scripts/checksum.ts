import { createHash } from "node:crypto";
import { Timestamp } from "firebase-admin/firestore";

function canonical(value: unknown): unknown {
  if (value instanceof Date) return { time: value.getTime() };
  if (value instanceof Timestamp) return { time: value.toMillis() };
  if (Array.isArray(value)) return value.map(canonical);
  if (typeof value === "object" && value !== null) {
    return Object.entries(value).sort(([a], [b]) => a < b ? -1 : 1).map(([key, child]) => [key, canonical(child)]);
  }
  return value;
}

/** Prüfsumme eines Dokuments, unabhängig von Feldreihenfolge und Datumstyp. */
export function checksum(document: unknown): string {
  return createHash("sha256").update(JSON.stringify(canonical(document))).digest("hex");
}

export type State = "open" | "keptChanged" | "keptDeleted" | "conflict";

/**
 * Darf der Umzug dieses Dokument schreiben? `open` nur, wenn es noch nie
 * umgezogen ist oder seitdem niemand etwas daran geändert hat.
 */
export function targetState(current: unknown, migratedChecksum: string | undefined): State {
  if (migratedChecksum === undefined) return current === undefined ? "open" : "conflict";
  if (current === undefined) return "keptDeleted";
  return checksum(current) === migratedChecksum ? "open" : "keptChanged";
}
