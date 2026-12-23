# 06 – Sicherheit & Multi-Tenancy

> **Status:** Regeln und Functions gebaut und im Emulator getestet. Im echten Projekt aktiv sind bisher die Firestore-Regeln und `recipeImport`.

## Trennung der Konten
Alle Daten liegen unter `users/{uid}` und gehören genau einem Konto ([ADR-0002](../adr/0002-geteiltes-konto-statt-gruppen.md)). Mehrere Geräte im selben Konto haben dieselben Rechte.

| Ebene | Mechanismus |
|---|---|
| Server | Firestore- und Storage-Regeln: Zugriff nur bei `request.auth.uid == uid` |
| App | Alles Nutzerbezogene hängt an `currentUidProvider` |
| Functions | Umgehen die Regeln und prüfen die UID deshalb selbst |

## Firestore-Regeln
[`firestore.rules`](../../firestore.rules) setzt das [Datenmodell](03-data-model.md) durch.

| Pfad | Lesen | Schreiben |
|---|---|---|
| `users/{uid}` | Eigentümer, nur einzeln | Eigentümer, kein Löschen |
| `users/{uid}/recipes/{id}` | Eigentümer | Eigentümer |
| `users/{uid}/aiUsage/{Tag}` | Eigentümer | nur die Function |
| `config/app` | alle, nur einzeln | nur die Konsole |
| alles andere, auch `_rtdbMigration` | niemand | niemand |

- Geprüft werden Pflichtfelder, Typen, Längen und dass keine fremden Felder dazukommen. Das gilt beim Ändern für das ganze Dokument, auch wenn die App nur einzelne Felder schickt. Umgezogene Rezepte müssen die Grenzen deshalb auch einhalten, sonst lassen sie sich nicht mehr ändern.
- Grenzen, die nicht im Datenmodell stehen: `sourceUrl` 1 bis 2.000 Zeichen, `totalMinutes` 0 bis 100.000.
- Textlängen zählen in UTF-16-Einheiten, ein Emoji also mindestens doppelt. Die Eingabefelder begrenzen genauso.
- `updatedAt` muss die Serverzeit sein. `createdAt` bleibt beim Ändern gleich. Beim Anlegen ist es frei, damit „Rückgängig“ das alte Datum behält.
- `cover`, `attachments` und `photoPath` dürfen nur auf Bilder im eigenen Konto zeigen.

**Was die Regeln nicht prüfen:** Regeln kennen keine Schleifen und werten höchstens 1.000 Ausdrücke aus. Bei `ingredients` und `steps` prüfen sie deshalb nur, dass es Listen mit höchstens 200 Einträgen sind, nicht den Inhalt der Einträge. Ob ein Bild wirklich existiert und `createdAt` beim Anlegen stimmt, prüfen sie auch nicht. Falsche Einträge kann nur schreiben, wem das Konto gehört. Die App muss sie beim Lesen aushalten. Neue Prüfungen am Rezept brauchen den Test mit vollständig gefülltem Rezept, denn sonst lehnt der Server große Rezepte ab.

## Storage-Regeln
[`storage.rules`](../../storage.rules) erlaubt dem Eigentümer Lesen, Schreiben und Löschen unter `recipes/{recipeId}/`, `profile/` und `imports/{importId}/`. Erlaubt sind JPEG, PNG und WebP unter 10 MB. Auflisten ist gesperrt. Die Regeln sehen nur den angegebenen Typ, nicht den Inhalt der Datei. Dateien der alten App liegen außerhalb und sind über diese Regeln nicht erreichbar, ihre Download-URLs gelten unabhängig davon weiter.

## Konto löschen
`onUserDeleted` läuft nach dem Löschen des Kontos in Firebase Auth und entfernt `users/{uid}` in Firestore samt Unterordnern, `users/{uid}/` in Storage und die alten Daten in der Realtime Database, solange es sie gibt. Schlägt ein Schritt fehl, laufen die anderen trotzdem, und Firebase wiederholt den Aufruf. Jeder Schritt darf mehrfach laufen. Mehrere Konten einzeln löschen: `deleteUsers()` löst keine Ereignisse aus.

## Bilder aufräumen
`cleanupImages` läuft täglich um 03:30 Uhr ([ADR-0006](../adr/0006-bilder-in-cloud-storage.md)).

| Bild | Was passiert |
|---|---|
| in einem Rezept oder Profil genannt | bleibt, eine alte Marke verschwindet |
| nirgends genannt, jünger als 7 Tage | bleibt, denn Handys laden Bilder teils vor dem Rezept hoch |
| nirgends genannt, älter | bekommt das Metadatum `orphanedAt` |
| seit 30 Tagen markiert | wird gelöscht |
| Importfoto, älter als 1 Tag | wird gelöscht |

Bild und Vorschau werden immer gemeinsam behandelt. Lassen sich die Rezepte eines Kontos nicht lesen, bleibt dort alles liegen. Dateien außerhalb der Ordner aus dem Datenmodell fasst die Function nicht an.

## App Check
`recipeImport` verlangt ein gültiges App-Check-Token, weil jeder Aufruf Geld kostet. Für Firestore und Storage wird App Check nur beobachtet.

## Schlüssel und Protokolle
- Vertex AI läuft über das Dienstkonto. Im Repository und in `functions/.env` steht kein Schlüssel.
- Protokolle enthalten keine Inhalte, keine Adressen und keine UID.

## Tests
```bash
npm --prefix functions test                # Units, darunter die Prüfung von Links
npm --prefix functions run test:emulator   # Regeln und Functions im Emulator, braucht Java 25
```
Vor einem Deploy der Regeln die aktiven Regeln auslesen und den Unterschied vorlegen ([CLAUDE.md](../../CLAUDE.md)).
