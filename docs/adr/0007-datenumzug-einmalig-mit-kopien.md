# ADR-0007: Einmaliger Datenumzug mit Kopien

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Mit den Gruppen entfällt der Zugriff auf Rezepte anderer. Niemand soll dabei Rezepte verlieren.

## Entscheidung
Ein Skript zieht alle Konten an einem Stichtag um. Wer heute über eine Gruppe Rezepte sieht, bekommt sie einmalig als Kopie. Das Skript ist wiederholbar, protokolliert die Herkunft und kann trocken laufen.

## Betrachtete Alternativen
- **Nur eigene Rezepte umziehen** – Nutzer verlören Rezepte.
- **Umzug je Nutzer beim ersten Start** – braucht dauerhaften Zugriff auf fremde Daten.

## Konsequenzen
Vorbild: [Movies ADR-0013](https://github.com/Manz2/movies/blob/main/docs/adr/README.md). Tabelle der Zuordnung: [03 – Datenmodell](../architecture/03-data-model.md#umzug-aus-der-realtime-database).
