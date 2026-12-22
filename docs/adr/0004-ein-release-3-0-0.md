# ADR-0004: Alles in einem Release 3.0.0

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
Neuer Kern, neue Oberfläche, KI-Import und Datenumzug hängen zusammen.

## Entscheidung
Es gibt kein Zwischenrelease. `v2.4.0` wird nach `main` gemergt und bleibt als Commit `b2bcddf` erhalten, danach ersetzt die neue App die alte sofort. Bis 3.0.0 ist `main` nicht releasefähig.

## Betrachtete Alternativen
- **Brücken-Version 2.5** – verworfen, die App darf zwischendurch kaputt sein.

## Konsequenzen
Alte Apps können nach dem Umzug nur noch lesen und melden das nicht selbst. Das Umzugsskript legt dort deshalb ein Rezept „Bitte PlatePal aktualisieren“ an. 3.0.0 prüft von Anfang an eine Mindestversion.
