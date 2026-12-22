# ADR-0002: Geteiltes Konto statt Gruppen

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Die alte App kannte Gruppen. In der Praxis teilt man sich ein Nutzerkonto.

## Entscheidung
Gruppen, Rollen und Einladungen entfallen. Alle Daten gehören genau einem Konto, das auf mehreren Geräten gleichzeitig angemeldet sein darf. Geräte-Einstellungen (Schriftgröße, Aussehen, Sprache) liegen auf dem Gerät. Beim Bearbeiten werden nur geänderte Felder geschrieben.

## Betrachtete Alternativen
- **Gemeinsame Kochbücher mit Rollen** – der aufwendigste Teil des Umbaus, ohne dass ihn jemand braucht.

## Konsequenzen
Konto löschen und Rezepte löschen betreffen alle Geräte. Die Dialoge sagen das. Ein Passwortwechsel meldet andere Geräte ab.
