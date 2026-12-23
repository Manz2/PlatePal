# Release 3.0.0

> **Status:** vorbereitet, noch kein Schritt am echten Projekt ausgeführt.

Jeder Schritt mit „Freigabe“ trifft echte Nutzer und braucht vorher ein ausdrückliches Ja.

## Einmalig einrichten
| Was | Wo |
|---|---|
| Alten OpenAI-Schlüssel sperren | OpenAI-Konto |
| Vertex AI API aktivieren, Dienstkonto der Functions mit Rolle „Vertex AI User“ | Google Cloud Console |
| Firestore im nativen Modus. Fehlt die Datenbank, in `europe-west3` anlegen | Firebase-Konsole |
| App Check: App Attest für `com.platePal.ios`, Play Integrity für `com.platepal.android` | Firebase-Konsole |
| `google-services.json` herunterladen | Firebase-Konsole, Projekteinstellungen |
| Upload-Schlüssel für den Play Store. War die App schon dort, muss es der bisherige sein | Play Console, App-Signatur |

In Codemagic ist das Repository verbunden. Dort noch:
- Von „Workflow Editor“ auf `codemagic.yaml` umstellen und den automatischen Start des alten „Default Workflow“ ausschalten.
- Integration `Codemagic_01` für App Store Connect (gleicher Name wie in Movies). Die Nummer der App findet der Workflow über die Bundle-ID selbst.
- Signatur für `com.platePal.ios`: Distribution-Zertifikat und App-Store-Profil unter „Code signing identities“. Die App-ID braucht im Apple-Developer-Portal vorher die Fähigkeit **App Attest**, sonst schlägt das Signieren fehl.
- Nur für Android: Gruppe `platepal` mit dem Inhalt von `google-services.json` als `GOOGLE_SERVICES_JSON`, und der Keystore unter dem Namen `platepal_upload`.

Die App-ID aus dem App Store gehört außerdem in `storeUris` (`lib/app/update_required_screen.dart`).

## 1. Backend bereitstellen (Freigabe)
Zuerst die aktiven Regeln von Firestore, Storage und Realtime Database auslesen und den Unterschied vorlegen. Dann einzeln:
```bash
firebase deploy --project platepal-manz --only firestore:rules
firebase deploy --project platepal-manz --only firestore:indexes
firebase deploy --project platepal-manz --only functions:onUserDeleted
firebase deploy --project platepal-manz --only functions:recipeImport
```
**Storage-Regeln noch nicht ersetzen.** Die neuen Regeln sperren die Ordner der alten App, sie könnte dann keine Bilder mehr hochladen. Zum Testen genügen die aktiven Regeln, die Ordner von 3.0.0 sind darin schon erlaubt.

Datenbank und Firestore-Regeln lassen sich auch ohne Computer in der Firebase-Konsole einrichten: Datenbank `(default)` in `europe-west3` anlegen, dann den Inhalt von [`firestore.rules`](../firestore.rules) unter „Regeln“ einfügen. Solange die Datenbank fehlt oder im falschen Modus läuft, zeigt die App „Kein Netz in der Küche“.

**Datenbank im Datastore-Modus:** Meldet die Firebase-Konsole diesen Modus, muss die Datenbank erst umgestellt werden. Das geht in der Standard Edition nur, solange sie leer ist, etwa in der Cloud Shell:
```bash
gcloud firestore databases describe --database='(default)' --project=platepal-manz
gcloud firestore databases update --database='(default)' --type=firestore-native --project=platepal-manz
```
Danach noch einmal `describe` und prüfen:

| Feld | Soll | Sonst |
|---|---|---|
| `type` | `FIRESTORE_NATIVE` | Umstellung hat nicht geklappt, meist weil Daten in der Datenbank liegen |
| `realtimeUpdatesMode` | nicht `…_DISABLED` | `update` mit `--enable-realtime-updates`, dauert etwa 40 Minuten. Die App liest nur über Echtzeitaktualisierungen |
| `locationId` | beliebig | Der Standort bleibt, wie er ist. Der Code hängt nicht daran, denn keine Function reagiert auf Firestore-Ereignisse |

Danach die Regeln veröffentlichen. Zusätzliche Indizes braucht die App nicht.

## 2. Auf echten Geräten testen
Beide Builds in Codemagic starten und über TestFlight und den internen Test im Play Store verteilen. Mit einem **neuen Testkonto** arbeiten, nicht mit einem, das umziehen soll.

Automatische Tests decken das nicht ab:
- [ ] Kamera und Galerie, auch gedrehte Fotos und HEIC
- [ ] KI-Import mit gedrucktem Rezept, Handschrift, mehreren Fotos und mindestens fünf Rezeptseiten
- [ ] App Check auf beiden Plattformen
- [ ] Flugmodus: lesen, ändern, Bild hinzufügen, danach wieder online
- [ ] Zwei Handys im selben Konto
- [ ] Bestätigungs-Mail und „Passwort vergessen“
- [ ] Timer im Kochmodus mit gesperrtem Bildschirm

## 3. Umzug proben
[Probe im Emulator und Trockenlauf](architecture/10-migration.md#ablauf), dann den Bericht durchgehen. Der Trockenlauf liest echte Daten und braucht eine Freigabe.

## 4. Store-Prüfung
3.0.0 in beiden Stores einreichen, Veröffentlichung auf **manuell** stellen. Beschreibung und Screenshots erneuern.

## 5. Stichtag (Freigabe)
1. Alte Realtime Database auf nur Lesen stellen, eine noch laufende Web-Version abschalten.
2. Bildspeicher sichern.
3. Umzug mit `--write` ausführen, Abgleich und Stichprobe prüfen.
4. Neue Storage-Regeln und das Aufräumen bereitstellen:
   ```bash
   firebase deploy --project platepal-manz --only storage
   firebase deploy --project platepal-manz --only functions:cleanupImages
   ```
5. Umzug mit `--announce` wiederholen.
6. 3.0.0 in beiden Stores veröffentlichen und alle Handys eines gemeinsamen Kontos aktualisieren.

**Rückweg:** Bis Schritt 6 genügt es, die alte Datenbank und die alten Storage-Regeln wieder zu öffnen. Danach wird nur noch vorwärts korrigiert.

## 6. Danach
- Crashlytics, Function-Logs und Kosten eine Woche lang ansehen.
- Frühestens nach vier Wochen die alte Datenbank sperren.

## Spätere Releases und Hotfixes
1. Version in `pubspec.yaml` erhöhen und über einen PR nach `main` bringen.
2. Beide Workflows in Codemagic auf `main` starten.
3. Nach dem Test in den Stores veröffentlichen. Functions und Regeln nur bereitstellen, wenn sie sich geändert haben, und vor der App.
4. Muss eine alte Version weg, `minVersionIos` und `minVersionAndroid` in `config/app` erhöhen, aber erst wenn die neue Version in den Stores verfügbar ist.
