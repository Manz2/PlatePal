# ADR-0008: Nur eine Firebase-Umgebung

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Eine zweite Umgebung kostet Pflege und ist für die Größe der App nicht nötig.

## Entscheidung
Es gibt nur Prod (`platepal-manz`). Automatisierte Tests laufen im Emulator mit `demo-platepal`. Deploys und Datenskripte laufen nur auf ausdrückliche Anweisung.

## Betrachtete Alternativen
- **Eigenes Dev-Projekt** – doppelte Konfiguration.

## Konsequenzen
Wie [Movies ADR-0009](https://github.com/Manz2/movies/blob/main/docs/adr/0009-nur-prod-umgebung.md).
