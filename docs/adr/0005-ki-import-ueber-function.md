# ADR-0005: KI-Import mit ganzem Bild über eine Function

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Früher erkannte die App den Text auf dem Gerät und schickte ihn an ein Sprachmodell. Handschrift und Layout gingen dabei verloren.

## Entscheidung
Die App schickt ganze Fotos oder einen Link an die Function `recipeImport`. Diese fragt Gemini über Vertex AI mit festem Schema. ML Kit entfällt. Vertrag: [11 – KI-Import](../architecture/11-ai-import.md).

## Betrachtete Alternativen
- **Direkt aus der App (Firebase AI Logic)** – Link-Import und Tageslimit brauchen ohnehin einen Server.
- **Texterkennung auf dem Gerät behalten** – schlechter bei Handschrift, zwei Fehlerquellen.

## Konsequenzen
Muster aus Movies: [ADR-0025](https://github.com/Manz2/movies/blob/main/docs/adr/0025-ki-suche-ueber-cloud-function-und-gemini.md), [ADR-0026](https://github.com/Manz2/movies/blob/main/docs/adr/0026-ki-modell-gemini-3-8-flash-in-region-global.md).
