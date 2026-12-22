# 08 – Umgebung, Konfiguration & CI

> **Status:** GitHub Actions laufen. Codemagic ist vorbereitet, aber noch nie gelaufen.

## Firebase
Es gibt nur das echte Projekt `platepal-manz` ([ADR-0008](../adr/0008-nur-prod-umgebung.md)). Tests laufen in den Emulatoren unter `demo-platepal`. Projekt-IDs mit `demo-` erreichen nie echte Daten.

Deploys nennen das Projekt und genau ein Ziel, die Reihenfolge steht in [release.md](../release.md):
```bash
firebase deploy --project platepal-manz --only functions:recipeImport
```

## Dateien, die nicht im Repository liegen
| Datei | Wofür | Ohne sie |
|---|---|---|
| `android/app/google-services.json` | Firebase auf Android | App baut, startet aber nicht mit Firebase |
| `android/key.properties` | Signatur für den Play Store | Release-Build trägt den Debug-Schlüssel |
| `env/app.json` (Vorlage `env/example.json`) | App-Check-Debug-Token | SDK erzeugt einen Token und zeigt ihn im Log |
| `functions/.env` (Vorlage `functions/.env.example`) | Modell und Tageslimit der KI | Standardwerte aus dem Code |

`ios/Runner/GoogleService-Info.plist` ist eingecheckt. Die Datei kennzeichnet nur das Projekt, den Zugriff regeln die Rules.

## Mindestversion
`config/app` in Firestore kann alte Versionen sperren ([07](07-error-handling-and-observability.md)). Das Dokument wird nur in der Konsole geändert.

## CI: GitHub Actions
| Workflow | Prüft | Wann |
|---|---|---|
| [`ci.yml`](../../.github/workflows/ci.yml) | generierter Code, Analyse, Tests, Bildvergleiche, Functions, Rules | jeder PR und `main` |
| [`build.yml`](../../.github/workflows/build.yml) | Android-APK und iOS ohne Signatur | PRs mit Änderungen an der App |
| [`integration.yml`](../../.github/workflows/integration.yml) | [Durchlauf der ganzen App](09-testing.md#durchlauf-im-emulator) mit Bildschirmfotos | PRs, außer reine Doku |

Kein Workflow kennt Schlüssel oder erreicht das echte Projekt. GitGuardian meldet das erfundene Passwort des Testkontos in `integration_test/` als Fund. Es gilt nur im Emulator.

Die Flutter-Version steht in allen Workflows und in `codemagic.yaml` und wird überall gemeinsam geändert. `firebase-tools` 16 braucht Java 25, der Android-Build Java 21. Codemagic nutzt deshalb für beides Java 21 und `firebase-tools` 14.

## Release-Builds: Codemagic
[`codemagic.yaml`](../../codemagic.yaml) baut `ios-testflight` (lädt zu TestFlight hoch) und `android-release` (App Bundle zum Herunterladen). Beide starten nur von Hand. Einrichtung: [release.md](../release.md#einmalig-einrichten).
