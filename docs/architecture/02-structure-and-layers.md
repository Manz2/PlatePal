# 02 – Struktur & Schichten

> **Status:** in Umsetzung.

```text
lib/
  main.dart, bootstrap.dart
  app/                 App, Router (go_router), Theme
  core/                config, error, firebase, settings, time
  features/
    auth/              Anmelden, Registrieren, E-Mail bestätigen, Passwort vergessen
    today/             „Was gibt’s heute?“
    recipes/           Rezepte: Modell, Repository, Liste, Details, Editor, Anhänge
    cooking/           Kochmodus
    recipe_import/     KI-Import aus Foto und Link
    favorites/         Lieblingsteller
    settings/          Profil, Schriftgröße, Aussehen, Sprache, Konto
  shared/widgets/      Bausteine von „A Teller“ ohne Fachbezug
  l10n/                app_de.arb, app_en.arb, generierte Klassen
functions/             Cloud Functions (TypeScript), Umzugsskript
```

| Schicht | Darf verwenden | Darf **nicht** |
|---|---|---|
| `domain` | Dart, `freezed`-Annotationen, andere `domain`-Typen | Flutter, Firebase, Riverpod |
| `data` | `domain`, `core`, Firebase | Widgets, `BuildContext`, Navigation |
| `application` | `domain`, `data` (über Provider), `core` | Widgets, `BuildContext` |
| `presentation` | `application`-Provider, `domain`, `shared` | Repositories, DTOs, Firebase |
| `core`, `shared` | externe Pakete, `core` | `features/*` (Ausnahme: `app/` verdrahtet Features) |

- Features nutzen voneinander nur `domain`-Typen und Provider.
- Screens tragen `lädt`, `leer`, `Fehler`, `Daten` als eigene Zustände.
- Routen enthalten IDs, keine Objekte.
- `test/architecture_test.dart` prüft die Importgrenzen.
- Generierte Dateien (`*.g.dart`, `*.freezed.dart`, `app_localizations*.dart`) werden eingecheckt.
