# 01 – Überblick

> **Status:** App und Functions gebaut, noch nicht veröffentlicht.

## Zweck
PlatePal sammelt eigene Rezepte und begleitet beim Kochen, auf iOS und Android. Neue Rezepte liest die KI aus Fotos (auch handschriftlich) oder aus einem Link. Wer Rezepte teilen will, nutzt ein gemeinsames Konto ([ADR-0002](../adr/0002-geteiltes-konto-statt-gruppen.md)).

## Qualitätsziele
| Priorität | Ziel | Geprüft durch |
|---|---|---|
| 1 | **Schnell:** Rezepte sofort sichtbar | [Zielwerte im Plan](../refactoring-plan.md#qualität-und-zielwerte) |
| 2 | **Getrennte Konten:** jeder sieht nur eigene Daten | Rules-Tests, [Sicherheit](06-security-and-multi-tenancy.md) |
| 3 | **Ohne Netz nutzbar:** lesen, kochen, ändern | [Datenfluss](04-state-and-data-flow.md) |
| 4 | **Wartbar:** klare Schichten, austauschbare Datenquellen | `test/architecture_test.dart`, [Tests](09-testing.md) |

## Aufbau
```mermaid
flowchart LR
  subgraph Gerät
    ui[Screens] --> prov[Riverpod-Provider] --> repo[Repositories]
    repo --> cache[(Firestore-Cache)]
    repo --> files[(Bilder und<br/>Upload-Warteschlange)]
  end
  subgraph Firebase
    auth[Auth]
    fs[(Firestore)]
    st[(Storage)]
    imp[recipeImport]
    del[onUserDeleted]
    clean[cleanupImages]
  end
  prov --> auth
  cache <--> fs
  files <--> st
  repo --> imp
  imp --> gem[Gemini über Vertex AI]
  imp --> web[Rezeptseiten]
  auth -- Konto gelöscht --> del --> fs & st
  clean -- täglich --> st
```

## Stack
| Bereich | Technologie |
|---|---|
| UI | Flutter, `material_ui`, eigenes [Design-System](05-design-system.md) |
| State & DI | `flutter_riverpod` mit Generator |
| Modelle | `freezed` |
| Navigation | `go_router` |
| Daten | Cloud Firestore mit Offline-Cache, Cloud Storage |
| Anmeldung | `firebase_auth` (E-Mail und Passwort) |
| Backend | Cloud Functions, TypeScript, Node 22, `europe-west3` |
| KI | Gemini über Vertex AI ([11](11-ai-import.md)) |
| Betrieb | Crashlytics, App Check |
| Texte | `gen-l10n`, Deutsch und Englisch |
| CI und Release | GitHub Actions, Codemagic ([08](08-environments-config-ci.md)) |
