# PlatePal

[![CI](https://github.com/Manz2/PlatePal/actions/workflows/ci.yml/badge.svg)](https://github.com/Manz2/PlatePal/actions/workflows/ci.yml)

Eigene Rezepte sammeln und kochen, für iOS und Android. Neue Rezepte liest die KI aus einem Foto oder einem Link.

| Thema | Dokument |
|---|---|
| Umbau zu 3.0.0 und Stand | [docs/refactoring-plan.md](docs/refactoring-plan.md) |
| Architektur | [docs/architecture](docs/architecture/README.md) |
| Entscheidungen | [docs/adr](docs/adr/README.md) |
| Design | [docs/mockups](docs/mockups/) |
| Release | [docs/release.md](docs/release.md) |

## Entwickeln

Voraussetzung ist Flutter 3.50.4.

```bash
flutter pub get
dart run build_runner build   # nach Änderungen an freezed- und Riverpod-Klassen
flutter analyze
flutter test                  # einschließlich Bildvergleiche
flutter test --update-goldens # Bilder neu aufnehmen
flutter run --dart-define-from-file=env/app.json   # Vorlage: env/example.json
```

Für Android wird zusätzlich `android/app/google-services.json` aus der Firebase-Konsole gebraucht. Die Datei liegt nicht im Repository.
