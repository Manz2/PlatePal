import { getApp } from "firebase-admin/app";
import { getDatabase } from "firebase-admin/database";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { region } from "firebase-functions/v1";

/** Alle Daten eines Kontos. Jeder Schritt darf mehrfach laufen. */
export async function deleteUserData(uid: string): Promise<void> {
  // Eine leere Kennung würde den Zweig aller Nutzer treffen.
  if (uid === "" || uid.includes("/")) throw new Error("Ungültige UID");
  const firestore = getFirestore();
  const deletions: Promise<unknown>[] = [
    firestore.recursiveDelete(firestore.collection("users").doc(uid)),
    getStorage().bucket().deleteFiles({ prefix: `users/${uid}/`, force: true }),
  ];
  // Übergangszeit: Rezepte der alten App. Ohne databaseURL gibt es keine Realtime Database mehr.
  if (getApp().options.databaseURL) {
    deletions.push(getDatabase().ref("users").child(uid).remove());
  }

  const failures = (await Promise.allSettled(deletions)).filter(
    (result) => result.status === "rejected",
  );
  if (failures.length > 0) {
    throw new AggregateError(
      failures.map(({ reason }): unknown => reason),
      "User data deletion failed",
    );
  }
}

// Auth-Ereignisse gibt es nur in der 1. Generation. failurePolicy wiederholt bei Fehlern.
export const onUserDeleted = region("europe-west3")
  .runWith({ failurePolicy: true, timeoutSeconds: 300 })
  .auth.user()
  .onDelete(({ uid }) => deleteUserData(uid));
