# ADR-0006: Bilder in Cloud Storage mit Warteschlange

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Rezepte haben ein Titelbild und bis zu 8 Anhänge. Storage-Uploads überleben, anders als Firestore-Schreibvorgänge, weder fehlendes Netz noch einen Neustart.

## Entscheidung
Die App verkleinert Bilder (1.600 px und 400 px Vorschau), legt sie lokal ab, speichert das Rezept sofort mit den Zielpfaden und lädt die Dateien im Hintergrund hoch. Bis dahin zeigt sie die lokale Datei. Eine tägliche Function markiert Bilder ohne Rezept und löscht sie nach 30 Tagen.

## Betrachtete Alternativen
- **Auf den Upload warten** – blockiert das Speichern ohne Netz.

## Konsequenzen
Andere Geräte sehen ein Bild erst nach dem Upload und zeigen bis dahin einen Platzhalter.
