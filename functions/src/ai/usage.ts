import { FieldValue, type Firestore } from "firebase-admin/firestore";

import { importError } from "./errors";

export const DAILY_LIMIT = 30;

/**
 * Tageslimit je Konto aus `AI_DAILY_LIMIT`. Ein Tippfehler in der
 * Konfiguration führt zum Standard, sperrt also niemanden aus.
 */
export function resolveDailyLimit(env: NodeJS.ProcessEnv = process.env): number {
  const text = env.AI_DAILY_LIMIT?.trim();
  if (!text || !/^\d+$/.test(text)) return DAILY_LIMIT;
  const value = Number(text);
  return Number.isSafeInteger(value) && value > 0 ? value : DAILY_LIMIT;
}

/** Tagesschlüssel `JJJJ-MM-TT` in der Zeitzone der Nutzer. */
export function usageDayKey(now: Date): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: "Europe/Berlin",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
}

/**
 * Zählt einen Import in `users/{uid}/aiUsage/{Tag}` und wirft
 * `resource-exhausted`, wenn das Tageslimit erreicht ist.
 */
export async function consumeDailyQuota(
  firestore: Firestore,
  uid: string,
  now: Date,
  limit: number,
): Promise<void> {
  const ref = firestore.collection("users").doc(uid).collection("aiUsage").doc(usageDayKey(now));
  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const raw: unknown = snapshot.exists ? snapshot.get("count") : 0;
    const count = typeof raw === "number" ? raw : 0;
    if (count >= limit) throw importError("quota");
    transaction.set(ref, { count: count + 1, updatedAt: FieldValue.serverTimestamp() });
  });
}
