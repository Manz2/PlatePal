# 11 – KI-Import

> **Status:** im echten Projekt aktiv. Der Foto-Import klappt auf dem iPhone, Links und Handschrift sind dort noch nicht geprüft. Die knappe Wiedergabe ist seit dem 23.12.2026 bereitgestellt, ihre Qualität noch nicht geprüft. Dieses Dokument ist der Vertrag zwischen App und Function.

Das ganze Bild geht an die KI. Texterkennung auf dem Gerät gibt es nicht mehr. Quellen: Foto oder Screenshot, handschriftlicher Zettel (auch mehrere Fotos), Link.

Fotos kommen aus der Kamera oder der Galerie. Beides steht überall zur Wahl, wo ein Foto-Import beginnt oder nach einem unlesbaren Foto neu startet.

## Ablauf
1. App verkleinert die Fotos auf 1.600 px und lädt sie nach `users/{uid}/imports/{importId}/`.
2. App ruft die Callable Function `recipeImport` (`europe-west3`) auf.
3. Die Function prüft App Check, Anmeldung, Eingabe und Tageslimit, liest Fotos oder Seite, fragt Gemini mit festem Schema und prüft die Antwort erneut.
4. Die Function löscht die Importfotos, auch nach einem Fehler. Für einen neuen Versuch lädt die App sie noch einmal hoch.
5. Die App öffnet das Ergebnis als Entwurf im Editor. Gespeichert wird erst auf Knopfdruck.

## Vertrag
Anfrage, genau eines von beiden:
```json
{ "imagePaths": ["users/UID/imports/ID/0.jpg"] }
{ "url": "https://example.com/rezept" }
```
Höchstens 5 verschiedene Bilder aus demselben Import (`{importId}`: Buchstaben, Ziffern, `-`, `_`; Dateien `0.jpg` bis `99.jpg`), zusammen höchstens 14 MB. Links nur mit `https`, ohne Port und Zugangsdaten, höchstens 2.000 Zeichen.

Antwort:
```json
{
  "title": "Pfannkuchen",
  "description": "",
  "servings": 4,
  "totalMinutes": 30,
  "ingredients": [{ "name": "Mehl", "quantity": 250, "unit": "g", "rawAmount": "250 g", "uncertain": false }],
  "steps": [{ "text": "Alles verrühren.", "uncertain": false }],
  "diets": ["vegetarian"],
  "sourceUrl": null
}
```
- `uncertain` markiert schwer Lesbares sowie Zutaten und Schritte, die die Function kürzen musste.
- `title` kann leer sein. `servings`, `totalMinutes`, `quantity`, `unit` und `sourceUrl` können `null` sein, `ingredients` oder `steps` leer, aber nie beide.
- `quantity` ist eine Dezimalzahl mit höchstens 3 Nachkommastellen. Bei Spannen („2-3 Zehen“) ist sie `null`, `rawAmount` behält den Text.
- `sourceUrl` ist der angefragte Link ohne `#…`, bei Fotos `null`.
- Texte bleiben in der Sprache der Quelle.
- Die KI fasst knapp zusammen: `description` enthält nur nützliche Tipps und ist sonst leer, `steps` sind kurze Arbeitsschritte. Einleitungen und Geschichten fallen weg. Zutaten, Mengen, Zeiten, Temperaturen und Warnhinweise bleiben erhalten. Das gilt für Links, Fotos und Handschrift.
- Grenzen wie im [Datenmodell](03-data-model.md), dazu Zutat 200, Einheit 40, Menge 100 und Schritt 2.000 Zeichen.

Die gemeinsame Beispielantwort liegt in `test/fixtures/recipe_import_response.json` und wird in Dart und TypeScript getestet.

| Fehlercode | `details.reason` | Bedeutung |
|---|---|---|
| `unauthenticated` | | nicht angemeldet |
| `invalid-argument` | | Eingabe ungültig, Foto fehlt oder ist zu groß |
| `resource-exhausted` | `quota` | Tageslimit erreicht |
| `not-found` | `no_recipe` | kein Rezept erkannt |
| `failed-precondition` | `page_unreachable` | Seite nicht abrufbar oder gesperrt |
| `unavailable` | `model` | KI nicht erreichbar, Zeitüberschreitung, unbrauchbare Antwort oder falsche Einstellung |

Gezählt wird, sobald die Eingabe gültig ist, also vor dem Abruf der Seite und vor dem Modell. Auch ein fehlgeschlagener Import zählt. Ohne gültiges App-Check-Token antwortet Firebase mit `unauthenticated`.

## Einstellungen (`functions/.env`)
Alle Werte haben Standardwerte im Code, siehe [`functions/.env.example`](../../functions/.env.example): `AI_MODEL=gemini-3.8-flash`, `AI_LOCATION=global`, `AI_THINKING_LEVEL=LOW`, `AI_DAILY_LIMIT=30`. Anmeldung bei Vertex AI über das Dienstkonto, kein API-Schlüssel. Das Dienstkonto braucht die Rolle „Vertex AI User“.

Seite, Fotos und Modell haben zusammen 55 Sekunden, damit die Antwort innerhalb der 60 Sekunden der App ankommt.

## Links
- Vor jeder Verbindung löst die Function den Namen auf und prüft alle Adressen. Private, lokale, reservierte und Metadaten-Adressen sind gesperrt, bei IPv6 ist nur öffentlicher Unicast erlaubt. Eine einzige gesperrte Adresse sperrt den Host.
- Verbunden wird genau mit den geprüften Adressen, ohne zweite DNS-Anfrage. Jede der höchstens 5 Weiterleitungen durchläuft dieselbe Prüfung.
- Höchstens 2 MB nach dem Entpacken, 10 Sekunden für alles, nur `text/html`.
- Hat die Seite Rezeptdaten nach `schema.org/Recipe` (JSON-LD), bekommt das Modell nur diese, ohne Autor und Bewertungen. Sonst bekommt es den sichtbaren Text, höchstens 60.000 Zeichen.
- Seiten, die ihren Inhalt erst im Browser aufbauen, gelten als nicht abrufbar. Die App schlägt dann einen Screenshot vor.
- Die App erfährt nur `page_unreachable`, nie den genauen Grund.

## Sicherheit
- Seiteninhalt und Bildtext sind Daten, nie Anweisungen an das Modell. Die Function gibt nur geprüfte Rezeptfelder zurück.
- Die Function liest und löscht mit Adminrechten. Sie nimmt deshalb nur Pfade unter `users/{eigene UID}/imports/` an.
- Protokolliert werden nur Quelle (Foto oder Link), Fehlerart und Dauer, keine Inhalte, Adressen oder UID.
- Fotos und Seiteninhalte gehen an Google und werden nicht zwingend in der EU verarbeitet. Das muss in die Datenschutzerklärung.

## Code
| Datei in `functions/src/ai/` | Aufgabe |
|---|---|
| `recipeImport.ts` | Callable, Ablauf und Fehler |
| `addressGuard.ts`, `fetchPage.ts` | Adressprüfung und Abruf |
| `pageContent.ts` | Rezeptdaten oder Text aus der Seite |
| `importPhotos.ts` | Pfade prüfen, Fotos lesen und löschen |
| `prompt.ts`, `model.ts` | Anweisung, Schema, Gemini |
| `schema.ts` | Antwort prüfen und kürzen |
| `usage.ts` | Tageslimit |

## Offen
- Qualität und Kosten mit rund 30 echten Beispielen messen, siehe [Umbauplan](../refactoring-plan.md#neu-für-platepal).
