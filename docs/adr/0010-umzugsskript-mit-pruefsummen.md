# ADR-0010: Umzugsskript mit Prüfsummen und sharp

- **Status:** angenommen
- **Datum:** 2026-12-22

## Kontext
[ADR-0007](0007-datenumzug-einmalig-mit-kopien.md) verlangt einen wiederholbaren Umzug. Das Skript aus Movies überschreibt das Ziel bei jedem Lauf. Hier kann ein Lauf auch nach der Freigabe nötig werden, dann liegen in Firestore schon Änderungen der Nutzer. Außerdem müssen Bilder verkleinert werden.

## Entscheidung
- `_rtdbMigration/{id}` speichert eine Prüfsumme des geschriebenen Dokuments. Geschrieben wird nur, was neu ist oder seit dem Umzug unverändert. Geändertes und Gelöschtes bleibt, wie es ist.
- Konten ohne Anmeldung in Firebase Auth ziehen nicht um. Niemand könnte ihre Daten je lesen oder löschen, und ein wiederholter Lauf legt so kein gelöschtes Konto neu an.
- Rezepte von Konten mit `deleted: true` werden auch nicht als Kopie in Gruppen übernommen.
- Bilder verkleinert `sharp`, nur als Entwicklungsabhängigkeit. Die Functions nutzen es nicht.

## Betrachtete Alternativen
- **Immer überschreiben wie in Movies** – verliert Änderungen aus der neuen App.
- **Vorhandene Dokumente immer überspringen** – belebt Gelöschtes wieder und übernimmt keine Nachzügler.
- **Bilder unverändert kopieren** – Listen lüden weiter Bilder mit mehreren MB, und Aufnahmeorte blieben in den Dateien.

## Konsequenzen
- Positiv: Ein Lauf lässt sich jederzeit wiederholen, ohne Änderungen zu verlieren.
- Negativ: `sharp` liest kein HEIC. Solche Bilder stehen im Bericht, die Originale bleiben liegen.
- Folgearbeiten: `onUserDeleted` löscht auch die Einträge des Kontos in `_rtdbMigration` (Feld `uid`).
