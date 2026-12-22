# 09 – Teststrategie

> **Status:** in Umsetzung.

| Ebene | Was | Werkzeuge | Ort |
|---|---|---|---|
| Unit | Domain-Logik, Mapper, Versionen | `flutter_test` | `test/features/<feature>/domain`, `test/core` |
| Repository | Firestore, KI-Import, Bilder-Warteschlange | `fake_cloud_firestore`, `mocktail`, Fakes | `test/features/<feature>/data`, `test/core/images` |
| Provider | Aktionen, Kontowechsel, `appGate` | `ProviderContainer.test` | `test/features/<feature>/application`, `test/app` |
| Widget | Screens über die echte App | `AppHarness` | `test/features/<feature>/presentation` |
| Bildvergleich | Aussehen hell und dunkel | `*_golden_test.dart`, `@Tags(['golden'])` | neben dem Screen-Test |
| Durchlauf | Ganze App vom neuen Konto bis zum Löschen | Android-Emulator, Firebase-Emulatoren | `integration_test/` |
| Architektur | Importgrenzen | `test/architecture_test.dart` | `test/` |

## Konventionen
- Kein Test spricht mit dem echten Firebase-Projekt.
- Die Struktur spiegelt `lib/`. Jeder Bugfix bekommt einen Test, der den Fehler zeigt.
- Gemeinsame Fakes: `test/helpers/fakes.dart` (Repositories), `image_fakes.dart` (Storage, Kompression), `recording_logger.dart`.
- Zeitlimits in Streams laufen in `testWidgets` mit `tester.pump(dauer)`, nicht in echter Zeit.
- Jeder Screen hat einen Test mit 360 × 640 und Textgröße 1,3.
- Die Beispielantwort `test/fixtures/recipe_import_response.json` teilen sich App und Function. Tests prüfen die Struktur, nicht die Werte.

## Pflichtfälle der Datenschicht
- **Rezepte:** genau die Felder des Datenmodells, nur geänderte Felder beim Bearbeiten, defekte Dokumente, Wiederherstellen, Trennung der Konten.
- **Bilder:** Neustart mit offener Warteschlange, kein doppelter Upload oder Download, Ablehnung, Verwerfen während des Uploads, Aufräumen, Abmelden.
- **Profil:** leerer Cache, Antwort des Servers, Zeitüberschreitung.
- **KI-Import:** Aufräumen bei Fehlern, jeder Fehlercode des Vertrags.

## Durchlauf im Emulator
`integration_test/app_test.dart` bedient die echte App auf einem Android-Emulator, in GitHub Actions über [`integration.yml`](../../.github/workflows/integration.yml). Auth, Firestore und Storage laufen in den Firebase-Emulatoren (`demo-platepal`) mit den echten Regeln, Bilder werden wirklich verkleinert und hochgeladen. Nach dem Speichern prüft der Test auf dem Server, nicht im Cache.

- **Ersetzt sind nur** die KI (feste Antwort), Kamera und Galerie (festes Foto) und Crashlytics. App Check bleibt aus.
- **Nicht dabei:** Functions. `onUserDeleted` und `recipeImport` haben eigene Emulator-Tests in `functions/`.
- **Schritte** stehen in `integration_test/support/walkthrough.dart`. `test/integration/walkthrough_test.dart` geht denselben Weg mit Fakes, deshalb fallen geänderte Texte und Knöpfe schon in `flutter test` auf.
- **Firebase** startet im Test als eigene App mit Demo-Werten (`support/emulator_firebase.dart`), ohne `bootstrap.dart` und ohne `google-services.json`. Eine Standard-App gibt es dann nicht: Neuer Code holt Firebase nur über die Provider aus `core/firebase`.
- **Ergebnis:** Artefakt `screenshots`, bei Fehlern dazu `integration-logs` mit logcat.

Lokal mit laufendem Android-Emulator, Java 25 für die Firebase CLI 16 in `JAVA_HOME_25_X64` und Java 21 in `JAVA_HOME_21_X64`:
```bash
flutter build apk --debug --target integration_test/app_test.dart
integration_test/run_android.sh
```

## Grenzen
- `fake_cloud_firestore` kennt weder Offline-Betrieb noch `hasPendingWrites` oder Rules.
- Verkleinern und die Storage-Anbindung laufen nur auf einem Gerät, also im Durchlauf. Die EXIF-Drehung prüft kein Test.

## Ausführen
```bash
flutter test
flutter test --exclude-tags golden
flutter test --update-goldens <datei>
```
