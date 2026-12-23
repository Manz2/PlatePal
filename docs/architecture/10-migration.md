# 10 – Datenumzug

> **Status:** Umzug der echten Daten am 23.12.2026 ohne Abweichung abgeschlossen. Das Hinweis-Rezept in der alten App steht aus.

Einmaliger Umzug von der Realtime Database und den alten Bildordnern nach Firestore und in die neue Bildstruktur. Begründung: [ADR-0007](../adr/0007-datenumzug-einmalig-mit-kopien.md) und [ADR-0010](../adr/0010-umzugsskript-mit-pruefsummen.md). Zuordnung der Felder: [03 – Datenmodell](03-data-model.md#umzug-aus-der-realtime-database).

## Aufbau
| Datei in `functions/scripts` | Aufgabe |
|---|---|
| `migrate-rtdb-to-firestore.ts` | Start, Sicherung, Bericht, Exit-Code |
| `options.ts` | Schalter und Schutz vor dem falschen Projekt |
| `legacy-mapping.ts` | altes Format zu neuem Rezept, reine Funktionen |
| `amount-parser.ts` | Mengen zerlegen, gleiche Regeln wie `amount_parser.dart` in der App |
| `image-copy.ts` | Bilder verkleinern und kopieren |
| `migration-run.ts`, `checksum.ts` | Schreiben, Wiederholung, Abgleich |
| `announcement.ts` | Hinweis-Rezept für die alte App |

App und Skript testen Mengen gegen dieselbe Datei [`test/fixtures/amounts.json`](../../test/fixtures/amounts.json).

## Schalter
| Schalter | Wirkung |
|---|---|
| `--project <projekt>` | Pflicht. `demo-*` nur mit lokalen Emulatoren, `platepal-manz` nur ohne |
| `--confirm <projekt>` | Pflicht beim echten Projekt, auch im Trockenlauf |
| `--write` | schreibt. Ohne den Schalter liest das Skript nur |
| `--backup-dir <ordner>` | Pflicht bei `--write`. Vor dem ersten Schreiben landet dort die ganze Realtime Database als JSON |
| `--uid <uid>` | nur ein Konto |
| `--announce` | legt nach einem Umzug ohne Abweichung das Hinweis-Rezept in den alten Konten an |
| `--report <datei>` | Ort des Berichts, sonst Sicherungsordner oder `local-backups/` |

Exit-Code: `0` in Ordnung, `1` Abweichung oder Fehler, `2` falscher Aufruf.

## Wiederholung
```mermaid
flowchart TD
  A[Rezept aus der alten Datenbank] --> B{Schon umgezogen?}
  B -- nein --> C{Dokument am Ziel?}
  C -- nein --> S[schreiben]
  C -- ja --> K[nicht anfassen, Abweichung melden]
  B -- ja --> D{Dokument noch da?}
  D -- nein --> G[gelöscht lassen]
  D -- ja --> E{Seit dem Umzug geändert?}
  E -- ja --> H[Änderung behalten]
  E -- nein --> F[nur bei neuer Quelle aktualisieren]
```

`_rtdbMigration/{id}` enthält `uid`, `kind` (`own`, `copy`, `profile`), `source`, `target`, `checksum` und `migratedAt`. Die ID ist der SHA-256 des Zielpfads. Rezept und Eintrag entstehen in einer Transaktion. Ein abgebrochener Lauf lässt sich einfach neu starten.

- Kopien aus Gruppen haben als ID den gekürzten SHA-256 aus Besitzer und Rezept-ID.
- Bild-IDs hängen am alten Pfad. Vorhandene Kopien werden nicht erneut übertragen, Originale nie gelöscht.
- Fehlt ein Rezept inzwischen in der alten Datenbank, bleibt es im Ziel und steht als `sourceGone` im Bericht.

## Was nicht oder verändert übernommen wird
Jeder Fall steht mit Pfad im Bericht. Namen, E-Mail-Adressen und Rezeptinhalte stehen dort nicht.

| Kennung | Bedeutung |
|---|---|
| `recipeBroken` | kein Rezept oder völlig leer, wird ausgelassen |
| `recipeDeleted` | als gelöscht markiert, wird ausgelassen |
| `titleMissing`, `listInvalid`, `dietInvalid`, `stepInvalid`, `ingredientEmpty`, `ingredientNameMissing`, `sourceUrlInvalid`, `createdAtUnknown` | Feld fehlt oder ist kaputt, der Rest zieht um |
| `sourceUrlInvalid` auch bei mehr als 2.000 Zeichen | Link fehlt, sonst ließe sich das Rezept nicht mehr ändern |
| `textShortened`, `listShortened` | auf die Grenze gekürzt, bei Rezepten mit alter Länge |
| `imageMissing`, `imageUnreadable`, `imageForeign`, `imagePlaceholder` | Bild fehlt, ist nicht lesbar, liegt außerhalb der alten Ordner oder war nur der Platzhalter |
| `favoriteDangling`, `favoriteOutsideGroup` | Favorit zeigt auf nichts oder auf ein Rezept außerhalb der Gruppe |
| `groupSelf`, `groupMemberMissing`, `groupMemberDeleted` | kein Konto zum Kopieren |
| `nameMissing` | kein Name in den alten Daten, es wird kein Profil angelegt |
| `noAuthUser` | Konto ohne Anmeldung, wird ausgelassen |
| `deletedButAuthExists` | als gelöscht markiert, Anmeldung besteht aber noch. Vor dem Umzug von Hand klären |
| `accountInvalid` | kein lesbares Konto, wird ausgelassen |
| `targetExists`, `failed`, `checkFailed` | Ziel belegt, Schreibfehler oder Abgleich falsch. Bei Rezepten eine Abweichung |

HEIC-Fotos kann `sharp` nicht lesen, sie erscheinen als `imageUnreadable`. Beim Umzug der echten Daten wurde das betroffene Foto vorab von Hand in JPEG umgewandelt.

## Ablauf
Jeder Zugriff auf das echte Projekt braucht eine ausdrückliche Freigabe. Sicherungen und Berichte enthalten Nutzerdaten oder UIDs und gehören nur nach `local-backups/` (von Git ausgenommen). Benötigt werden Node 22, die Firebase CLI (Version 14 mit Java 21) und Anmeldedaten über Application Default Credentials.

1. **Probe im Emulator** mit einem Export aus `local-backups/rtdb.json`. Ohne Auth-Emulator entfällt die Prüfung auf Konten ohne Anmeldung, ohne eingespielte Bilder meldet der Lauf sie als fehlend.
   ```bash
   firebase emulators:start --only database,firestore,storage --project demo-platepal
   ```
   In einem zweiten Terminal:
   ```bash
   export FIREBASE_DATABASE_EMULATOR_HOST=127.0.0.1:9000 FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 FIREBASE_STORAGE_EMULATOR_HOST=127.0.0.1:9199
   curl -X PUT -H 'Authorization: Bearer owner' --data-binary @local-backups/rtdb.json 'http://127.0.0.1:9000/.json?ns=demo-platepal'
   npm --prefix functions run build
   npm --prefix functions run migrate:rtdb -- --project demo-platepal --write --backup-dir local-backups/probe
   ```
2. **Trockenlauf mit echten Daten** in einem neuen Terminal ohne Emulator-Variablen. Auffälligkeiten im Bericht durchgehen.
   ```bash
   npm --prefix functions run migrate:rtdb -- --project platepal-manz --confirm platepal-manz
   ```
3. **Stichtag:** alte Datenbank auf nur Lesen stellen, Bildspeicher sichern, dann schreiben. Das Skript sichert die Datenbank selbst.
   ```bash
   npm --prefix functions run migrate:rtdb -- --project platepal-manz --confirm platepal-manz --write --backup-dir local-backups
   ```
4. **Abgleich:** Das Skript liest danach jedes Dokument und jede Bilddatei erneut und vergleicht Soll und Ist. Dazu eine Stichprobe von 20 Rezepten von Hand.
5. **Hinweis-Rezept:** denselben Aufruf mit `--announce` wiederholen. Wer Mitglieder in der Gruppe hat, sieht den Hinweis in der alten App mehrfach.

**Rückweg:** Bis zur Freigabe von 3.0.0 genügt es, die alte Datenbank wieder zu öffnen. Das Skript ändert dort nur das Hinweis-Rezept `-0-platepal-update`.

## Tests
- `npm --prefix functions test`: Mengen, Zuordnung, Schalter, Prüfsummen, Bilder.
- `npm --prefix functions run test:emulator`: der ganze Ablauf gegen Database, Firestore, Storage und Auth.
