# 11 – KI-Import

> **Status:** geplant. Dieses Dokument ist der Vertrag, gegen den App und Function gebaut werden.

Das ganze Bild geht an die KI. Texterkennung auf dem Gerät gibt es nicht mehr. Quellen: Foto oder Screenshot, handschriftlicher Zettel (auch mehrere Fotos), Link.

## Ablauf
1. App verkleinert die Fotos auf 1.600 px und lädt sie nach `users/{uid}/imports/{importId}/`.
2. App ruft die Callable Function `recipeImport` (`europe-west3`) auf.
3. Die Function prüft Anmeldung und Tageslimit, liest Fotos oder Seite, fragt Gemini mit festem Schema und prüft die Antwort erneut.
4. Die Function löscht die Importfotos.
5. Die App öffnet das Ergebnis als Entwurf im Editor. Gespeichert wird erst auf Knopfdruck.

## Vertrag
Anfrage, genau eines von beiden:
```json
{ "imagePaths": ["users/UID/imports/ID/0.jpg"] }
{ "url": "https://example.com/rezept" }
```
Höchstens 5 Bilder.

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
`uncertain` markiert schwer Lesbares. Die gemeinsame Beispielantwort liegt in `test/fixtures/recipe_import_response.json` und wird in Dart und TypeScript getestet.

| Fehlercode | `details.reason` | Bedeutung |
|---|---|---|
| `unauthenticated` | | nicht angemeldet |
| `invalid-argument` | | Eingabe ungültig |
| `resource-exhausted` | `quota` | Tageslimit erreicht |
| `not-found` | `no_recipe` | kein Rezept erkannt |
| `failed-precondition` | `page_unreachable` | Seite nicht abrufbar oder gesperrt |
| `unavailable` | `model` | KI nicht erreichbar oder Zeitüberschreitung |

## Einstellungen (`functions/.env`)
`AI_MODEL=gemini-3.8-flash`, `AI_LOCATION=global`, `AI_THINKING_LEVEL=LOW`, `AI_DAILY_LIMIT=30`. Anmeldung bei Vertex AI über das Dienstkonto, kein API-Schlüssel. Zeitlimit 60 Sekunden.

## Sicherheit
- Links: nur `https`, keine privaten oder internen Adressen (auch nicht nach Weiterleitung), höchstens 2 MB, 10 Sekunden.
- Seiteninhalt und Bildtext sind Daten, nie Anweisungen an das Modell.
- Protokolliert werden nur Fehlerart und Dauer, keine Inhalte und keine UID.
- Fotos und Seiteninhalte gehen an Google und werden nicht zwingend in der EU verarbeitet. Das muss in die Datenschutzerklärung.
