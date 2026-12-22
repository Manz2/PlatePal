# 07 – Fehlerbehandlung & Observability

> **Status:** in Umsetzung. Datenschicht umgesetzt.

## Fehlertypen
`Failure` ist eine `sealed class` in `core/error/`. Repositories **werfen** sie, Provider liefern sie als `AsyncError`. Höhere Schichten fangen nie Paket-Exceptions.

| Variante | Bedeutung |
|---|---|
| `NetworkFailure` | keine Verbindung, Zeitüberschreitung |
| `NotFoundFailure` | Rezept oder Bild existiert nicht |
| `PermissionFailure` | Rules lehnen ab, nicht angemeldet |
| `AuthFailure(code)` | `FirebaseAuthException`, abgelaufene Anmeldung bei Storage |
| `ImportFailure(reason)` | KI-Import, siehe [11](11-ai-import.md) |
| `UnexpectedFailure(error, stack)` | alles andere |

- Abbildung: `failureFromFirebase` (Firestore, Auth, Storage) und `FirebaseRecipeImportRepository` (Functions). Firestore-Zugriffe laufen über `firestoreCommand` und `firestoreStream`.
- **Kein `catch (_) {}`.** Ein Fehler geht als `Failure` an die UI oder an den `AppLogger`.
- Texte kommen aus den ARB-Dateien, nie aus Exceptions. Rückmeldungen stehen dort, wo gehandelt wurde.

- Provider wiederholen nur `NetworkFailure` von selbst (`retryWhenOffline`). Andere Fehler stehen sofort da, neu versucht wird auf Knopfdruck.

## Verhalten ohne Netz
| Bereich | Verhalten |
|---|---|
| Rezepte schreiben | Wirkt sofort lokal. Lehnt der Server später ab, nimmt Firestore die Änderung zurück und `RecipeActions` trägt den Fehler. |
| Defektes Rezept-Dokument | Fehlt in der Liste, wird einmal je Sitzung gemeldet, die anderen bleiben sichtbar. |
| Profil | Ein leerer Cache beweist nicht, dass kein Name existiert. Es zählt erst die Antwort des Servers. Nach 8 Sekunden kommt `NetworkFailure`, und die App öffnet sich trotzdem. |
| KI-Import | Braucht Netz. Bei Fehlern löscht die App die schon hochgeladenen Fotos. |

## Bilder
Ablauf und Gründe: [ADR-0006](../adr/0006-bilder-in-cloud-storage.md), Code: `core/images/cloud_image_store.dart`.

- Dateien und Warteschlange (`uploads.json`) liegen je Konto im Support-Verzeichnis der App.
- Uploads laufen nacheinander. Nach einem Fehler folgt eine Pause von 5 Sekunden, verdoppelt bis höchstens 10 Minuten. App-Start, Rückkehr in den Vordergrund und neue Bilder starten sofort (`imageUploadsProvider`).
- Lehnt der Server ein Bild dreimal ab, wird das als `error` gemeldet und das Bild fällt aus der Warteschlange. Einmal reicht nicht, weil auch ein abgelaufenes Token so aussieht.
- Heruntergeladene Bilder bleiben auf dem Gerät. Über 300 MB weichen die am längsten nicht genutzten, nie die noch nicht hochgeladenen.
- `clear()` beim Abmelden löscht auch Bilder, die noch auf den Upload warten.

## Mindestversion
`updateRequiredProvider` liest einmal je Start `config/app` direkt vom Server und vergleicht mit der installierten Version. Nur eine eindeutige Antwort sperrt die App (`AppGate.updateRequired`). Ohne Netz, bei Fehlern oder unlesbaren Angaben geht es normal weiter.

„Zum Store“ öffnet auf Android den Eintrag `com.platepal.android`. Die App-ID im App Store ist noch nicht eingetragen, deshalb führt iOS zur Suche nach „PlatePal“ (`storeUris` in `app/update_required_screen.dart`).

## Logging
`AppLogger` (`appLoggerProvider`):
- **Debug:** Konsole.
- **Release:** `info` und `warning` als Crashlytics-Breadcrumbs, `error` als nicht-fataler Fehler.
- Keine personenbezogenen Daten, keine Rezeptinhalte und keine Storage-Pfade in eigenen Meldungen.

## Crashlytics
- `bootstrap.dart` meldet nicht gefangene Fehler als fatal.
- `crashlyticsUserSyncProvider` setzt die UID beim Anmelden und leert sie beim Abmelden.
- In Debug-Builds ist die Sammlung aus.
