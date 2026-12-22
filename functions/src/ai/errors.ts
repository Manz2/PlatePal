import { HttpsError, type FunctionsErrorCode } from "firebase-functions/v2/https";

/** Fehlergründe laut Vertrag (docs/architecture/11-ai-import.md#vertrag). */
export type ImportErrorReason = "quota" | "no_recipe" | "page_unreachable" | "model";

const ERRORS: Record<ImportErrorReason, { code: FunctionsErrorCode; message: string }> = {
  quota: { code: "resource-exhausted", message: "Tageslimit für den Import erreicht" },
  no_recipe: { code: "not-found", message: "Kein Rezept erkannt" },
  page_unreachable: { code: "failed-precondition", message: "Die Seite lässt sich nicht abrufen" },
  model: { code: "unavailable", message: "Die KI ist gerade nicht erreichbar" },
};

export function importError(reason: ImportErrorReason): HttpsError {
  const { code, message } = ERRORS[reason];
  return new HttpsError(code, message, { reason });
}

export function invalidArgument(message: string): HttpsError {
  return new HttpsError("invalid-argument", message);
}
