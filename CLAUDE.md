# CLAUDE.md – PlatePal

Flutter-App (iOS und Android) zum Sammeln und Kochen eigener Rezepte, mit KI-Import aus Foto und Link. Backend: Firebase-Projekt `platepal-manz`. Aufbau, Stack und Doku folgen der App [Movies](https://github.com/Manz2/movies).

## Einstieg
**Vor jeder Arbeit lesen:** [`docs/refactoring-plan.md`](docs/refactoring-plan.md) (Umbau zu 3.0.0 und Stand), [`docs/architecture/`](docs/architecture/README.md) (verbindlich für neuen Code) und [`docs/adr/`](docs/adr/README.md) (Begründungen). Das Design steht in [`docs/mockups/`](docs/mockups/).

Neuer Code entsteht nur nach der Zielstruktur (`lib/app`, `lib/core`, `lib/features`, `lib/shared`, `functions/`). Die alte App (2.4.0) steht im Commit `b2bcddf`.

## Arbeitsweise
- Änderungen gehen über einen Pull Request nach `main`.
- **Code und Doku gemeinsam ändern.** Neue Entscheidungen, Abhängigkeiten, Abweichungen von Schichtregeln und Änderungen am Datenmodell bekommen ein ADR. Bestehende ADRs werden nicht umgeschrieben, sondern abgelöst.
- Der Status oben in einem Architekturdokument ist ein kurzer Satz, kein Änderungsprotokoll.
- Doku ist Markdown auf Deutsch, Code-Bezeichner auf Englisch, Diagramme als Mermaid, Links relativ.
- Das Repository ist öffentlich: keine Schlüssel, keine Nutzerdaten und keine offenen Sicherheitslücken in Code, Doku, Issues oder PRs.

## Architekturregeln (Kurzfassung)
Details: [`02-structure-and-layers.md`](docs/architecture/02-structure-and-layers.md).
- Feature-first: `lib/features/<feature>/{domain,data,application,presentation}`.
- `domain` kennt weder Flutter noch Firebase noch Riverpod. Repositories liefern Domain-Modelle oder `Failure`; DTOs verlassen `data/` nie.
- Kein `BuildContext` unterhalb der Presentation. Keine Snackbars: Rückmeldungen stehen dort, wo gehandelt wurde.
- State und DI nur über Riverpod (`@riverpod`), keine Singletons.
- Alles Nutzerbezogene hängt an `currentUidProvider`.
- Kein `catch (_) {}`: Fehler als `Failure` an die UI oder über `AppLogger`.
- Sichtbare Texte nur aus den ARB-Dateien (`app_de.arb`, `app_en.arb`).

## Befehle
```bash
flutter pub get
dart run build_runner build      # nach Änderungen an freezed-, Riverpod-Klassen
flutter gen-l10n                 # nach Änderungen an den ARB-Dateien
dart format lib test && flutter analyze && flutter test
flutter test --update-goldens <datei>   # Bildvergleiche neu aufnehmen, danach ansehen
```
- Generierte Dateien werden eingecheckt. `flutter analyze` muss ohne Hinweise durchlaufen.
- Screen-Tests starten die echte App über `test/helpers/app_harness.dart` mit Fakes aus `test/helpers/fakes.dart`.
- Farben nur aus `AppPalette`, Schriftstile aus `AppText`, Bausteine aus `lib/shared/widgets`.

## Umgebung & Sicherheit
Es gibt **nur Prod** ([ADR-0008](docs/adr/0008-nur-prod-umgebung.md)). Tests laufen ausschließlich im Emulator (`demo-platepal`).
- Deploys (`firebase deploy`) und Datenskripte treffen echte Nutzer: nur auf ausdrückliche Anweisung, immer einzeln mit `--only …`.
- Rules erst nach grünen Emulator-Tests; vorher die aktiven Prod-Rules auslesen und den Unterschied vorlegen.
- Datenumzug: Sicherung, Emulator, Trockenlauf, erst dann schreiben.
