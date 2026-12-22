# 09 – Teststrategie

> **Status:** in Umsetzung.

| Ebene | Was | Werkzeuge | Ort |
|---|---|---|---|
| Unit | Domain-Logik, Mapper, Versionen | `flutter_test` | `test/features/<feature>/domain`, `test/core` |
| Repository | Firestore, KI-Import, Bilder-Warteschlange | `fake_cloud_firestore`, `mocktail`, Fakes | `test/features/<feature>/data`, `test/core/images` |
| Provider | Aktionen, Kontowechsel, `appGate` | `ProviderContainer.test` | `test/features/<feature>/application`, `test/app` |
| Widget | Screens über die echte App | `AppHarness` | `test/features/<feature>/presentation` |
| Bildvergleich | Aussehen hell und dunkel | `*_golden_test.dart`, `@Tags(['golden'])` | neben dem Screen-Test |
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

## Grenzen
- `fake_cloud_firestore` kennt weder Offline-Betrieb noch `hasPendingWrites` oder Rules.
- Verkleinern, EXIF-Drehung und die Storage-Anbindung laufen nur auf einem Gerät.

## Ausführen
```bash
flutter test
flutter test --exclude-tags golden
flutter test --update-goldens <datei>
```
