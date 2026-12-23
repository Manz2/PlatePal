# Umbauplan PlatePal 3.0.0

> **Status:** in Umsetzung. Der aktuelle Stand je Phase steht unter [Stand](#stand).

PlatePal wird so aufgebaut wie [Movies](https://github.com/Manz2/movies): gleiche Ordner und Schichten, Firestore mit Offline-Cache, KI über Cloud Functions und dieselbe Art von Dokumentation. Movies hat denselben Umbau von der Realtime Database aus schon hinter sich. Gruppen und Web-Version entfallen: Wer Rezepte teilen will, nutzt gemeinsam ein Konto. Die neue Oberfläche in der Richtung „A Teller“ entsteht direkt auf diesem Kern.

## Kurzfassung

**Warum kein kompletter Technologiewechsel?** Flutter und Firebase sind nicht das Problem. Langsam und fehleranfällig ist, wie die App sie benutzt. Movies läuft auf demselben Stack schon mit dem Aufbau, den PlatePal braucht. Der handgeschriebene Dart-Code von PlatePal umfasst rund 4.900 Zeilen und lässt sich im selben Repository vollständig ersetzen. Konten, Store-Einträge und Rezepte bleiben erhalten.

**Was Nutzer merken**

- Rezepte stehen beim Start sofort da, auch ohne Netz in der Küche.
- Die Suche reagiert beim Tippen ohne Netzwerkzugriff und findet auch Zutaten.
- Änderungen erscheinen von selbst auf allen Geräten, die im selben Konto angemeldet sind.
- Der KI-Import funktioniert wieder und liest Fotos, Handschrift und Links.
- Portionen lassen sich umrechnen, weil Mengen echte Zahlen sind.

**Alles kommt in einer Version: 3.0.0.** Neuer Kern, neue Oberfläche, KI-Import, der Merge von `v2.4.0` und der Datenumzug erscheinen zusammen. Bis dahin darf die App auf `main` kaputt sein. In den Stores bleibt so lange die heutige Version.

Der KI-Import ist nach Aktenlage seit Oktober 2026 außer Betrieb und kommt erst mit 3.0.0 zurück.

## Movies als Vorlage

Was in Movies funktioniert, wird übernommen und nicht neu erfunden. Ohne Gruppen gehören auch in PlatePal alle Daten genau einem Konto, genau wie in Movies. Eigene Lösungen braucht PlatePal vor allem für Bilder und den Foto-Import, denn beides gibt es in Movies nicht.

| Bereich | Aus Movies übernehmen | In PlatePal anders |
| --- | --- | --- |
| Aufbau | [Ordner und Schichten je Feature](https://github.com/Manz2/movies/blob/main/docs/architecture/02-structure-and-layers.md) | Andere Features, sonst gleich |
| Zustand | Riverpod mit Generator, alles Persönliche hängt an `currentUidProvider` | Gleich |
| Daten | Firestore mit Offline-Cache, Schreiben ohne Warten auf den Server | Gleich, aber oft mehrere Geräte gleichzeitig im selben Konto |
| Zugriffsregeln | Regeln und Emulator-Tests im Repository | Gleich, dazu Regeln für Bilder |
| KI | [Function mit Gemini, festem Schema und Tageslimit](https://github.com/Manz2/movies/blob/main/docs/architecture/11-ai-search.md) | Eingabe sind Fotos und Links statt Suchtext |
| Datenumzug | Wiederholbares Skript mit Probelauf und Vollabgleich | Bilder ziehen mit um, Gruppenrezepte werden kopiert |
| Konto löschen | Function `onUserDeleted` räumt alle Daten auf | Räumt auch Bilder auf |
| Rückmeldungen | [Hinweise an Ort und Stelle statt SnackBar](https://github.com/Manz2/movies/blob/main/docs/adr/0024-rueckmeldungen-ohne-snackbar.md) | Gleich |
| Prüfungen und Release | GitHub Actions für Tests, Codemagic für iOS | Android-Release kommt dazu |
| Sprache | Texte in ARB-Dateien | Deutsch und Englisch statt nur Deutsch |

Code wird beim Übernehmen kopiert und angepasst, zum Beispiel Fehlertypen, Logging, Sitzungsende und das KI-Limit. Ein gemeinsames Paket für beide Apps lohnt sich erst, wenn sich die kopierten Teile über längere Zeit nicht unterscheiden.

## Ist-Zustand

Die Befunde stammen aus dem Lesen des Codes auf `main` (2.3.0) und dem nicht gemergten Branch `v2.4.0`. Die App selbst wurde dafür nicht gestartet, und die Firebase-Konsole war nicht einsehbar.

### Warum die App langsam ist

- **Suche:** Jeder Tastendruck lädt alle eigenen Rezepte, die Gruppenliste und danach nacheinander die Rezepte jedes Mitglieds neu. Bei vier Mitgliedern sind das sechs aufeinanderfolgende Abfragen pro Buchstabe (Issue #34).
- **Favoriten:** Jedes Rezept wird einzeln und nacheinander geholt.
- **Listen:** Alle Karten werden auf einmal gebaut, auch die unsichtbaren (Issue #45).
- **Bilder:** Uploads bis 5 MB landen unverkleinert im Speicher und werden so wieder geladen. Das Login-Bild `pizza.jpg` allein ist 4,2 MB groß.
- **Kein Offline-Betrieb:** Alles wird mit einmaligen Abfragen geholt. Es gibt keine Live-Aktualisierung und keinen gezielten Cache.

### Warum Änderungen schwerfallen

- **Eine Klasse für alles:** `BackendService` bedient sieben Interfaces mit Datenbank, Speicher, OCR und KI. Drei weitere Dateien erzeugen sich trotzdem eigene Instanzen davon.
- **Firebase überall:** 65 direkte Zugriffe auf Firebase-Singletons in 12 Dateien, auch in Ansichten. Ohne echtes Firebase ist damit nichts testbar.
- **Logik kennt die Oberfläche:** Controller öffnen Dialoge und navigieren selbst. Eine neue UI müsste deshalb auch die Logik anfassen.
- **Globale Variablen:** Filter, Schriftgröße, Theme und Ladezustände liegen global und überleben einen Kontowechsel teilweise.
- **Ungetypte Daten:** Zutaten und Schritte sind `List<dynamic>`, Mengen freier Text wie „1 Stück“.
- **Fehler verschwinden:** Beim Speichern wird nicht gewartet. Schlägt es fehl, sieht es trotzdem erfolgreich aus.
- **Kein Netz und doppelter Boden:** Der einzige Test ist die Flutter-Vorlage für eine Zähler-App. `pubspec.lock` und die Datenbankregeln sind nicht versioniert.

## Zielarchitektur

Jedes Feature hat dieselben vier Schichten wie in Movies: `presentation` zeigt an, `application` steuert, `data` spricht mit Firebase, und `domain` enthält die Fachlogik ohne jede Technik. So lässt sich die Oberfläche austauschen, ohne Speichern, Suchen oder Importieren anzufassen.

```mermaid
flowchart TB
  subgraph App["Flutter-App (je Feature)"]
    presentation --> application --> data
    presentation --> domain
    application --> domain
    data --> domain
  end
  data --> Auth
  data --> Firestore
  data --> Storage
  data --> Functions
  Functions --> Gemini["Gemini (Vertex AI)"]
  Functions --> Web["Rezept-Webseiten"]
```

Das folgt der [offiziellen Architekturempfehlung von Flutter](https://docs.flutter.dev/app-architecture/recommendations): getrennte Schichten, Repositories, unveränderliche Modelle und Daten, die nur in eine Richtung fließen.

### Ordnerstruktur

```text
lib/
  main.dart         ruft nur bootstrap() auf
  bootstrap.dart    Firebase, App Check, Crashlytics, Start
  app/              App, Router, Theme „A Teller“
  core/             config, domain, error, firebase, settings, time
  features/
    auth/           Anmelden, Registrieren, E-Mail bestätigen
    today/          Vorschlag „Was gibt's heute?“
    recipes/        Liste, Suche, Filter, Details, Editor
    cooking/        Kochmodus
    recipe_import/  KI-Import aus Foto und Link
    favorites/      Lieblingsteller
    settings/       Profil, Schriftgröße, Aussehen, Konto
      domain/ data/ application/ presentation/   (in jedem Feature)
  shared/widgets/   Bausteine ohne Fachbezug
  l10n/             app_de.arb, app_en.arb
functions/
  src/ai/           recipeImport, model, schema, usage
  src/users/        onUserDeleted
  scripts/          Datenumzug
docs/               architecture/, adr/, release.md
CLAUDE.md
firestore.rules     storage.rules, firestore.indexes.json
```

### Verbindliche Regeln

Die ersten sechs Regeln stammen aus der Movies-Doku, die letzten drei sind für PlatePal ergänzt.

- `domain` kennt weder Flutter noch Firebase noch Riverpod.
- Repositories geben fertige Fachmodelle zurück oder einen `Failure`. Datenbankformate verlassen `data` nie.
- `BuildContext`, Dialoge und Navigation gibt es nur in `presentation`.
- Ein Feature nutzt von einem anderen nur Fachmodelle und Provider, nie dessen Repositories oder Widgets.
- Alles Persönliche hängt an `currentUidProvider`. Beim Abmelden endet damit jede Verbindung von selbst.
- Kein Fehler wird verschluckt. Jeder landet als Hinweis beim Nutzer oder über `AppLogger` in Crashlytics.
- Eine Prüfung in der CI erzwingt die Grenzen zwischen den Schichten.
- Jeder Screen kennt vier Zustände: lädt, leer, Fehler, Daten.
- Routen enthalten IDs statt ganzer Objekte. So bleibt ein geöffnetes Rezept aktuell, wenn es auf einem anderen Gerät geändert wird.

## Oberfläche „A Teller“

Die neue Oberfläche folgt den [Mockups der Richtung A](https://claude.ai/artifact/GjnT5kQ5YTkqy1aSjVun9h), ohne den Wochenplan aus Richtung B und ohne alles, was mit Gruppen zu tun hat. Fast alles darin kommt mit den heutigen Daten aus.

| Im Mockup | Was der Kern dafür braucht |
| --- | --- |
| „Was gibt’s heute?“ mit einem Vorschlag | Zufällige Auswahl aus den geladenen Rezepten, ohne Server |
| Kochmodus mit Zutaten und Timer je Schritt | Reine Funktionen, die Zutaten und Zeiten im Text eines Schritts erkennen |
| Filter nach Ernährung, Sortieren nach Neueste oder A bis Z | Reine Funktion auf der geladenen Liste |
| Fotos und Zettel, bis zu 8 Bilder | Anhänge am Rezept und Uploads im Hintergrund |
| Hell, Dunkel, wie das Handy | Theme und Schriftgröße als Geräte-Einstellung, wie in Movies |

Die Mockups enthalten keine Gruppen mehr. Im Profil und beim Anlegen eines Kontos steht stattdessen ein kurzer Hinweis, wie man die App gemeinsam nutzt: auf jedem Handy mit demselben Konto anmelden.

Auch Portionen umrechnen, Import per Link, Passwort vergessen und die Anzeige noch nicht übertragener Änderungen sind gezeichnet. „Rückgängig“ steht wie in Movies an der Stelle des gelöschten Rezepts.

## Technologieentscheidungen

Der Stack ist derselbe wie in Movies. Die Versionen sind die am 22. Dezember 2026 auf pub.dev und bei Flutter veröffentlichten stabilen Stände.

| Bereich | Heute | Ziel | Grund |
| --- | --- | --- | --- |
| Framework | Flutter 3.19.5 | Flutter 3.50.4 | Aktuelle Firebase-Pakete brauchen mindestens 3.44. |
| UI-Bibliothek | `flutter/material.dart` | `material_ui` | Die eingebaute Variante ist seit [Flutter 3.50 veraltet](https://flutter.dev/blog/whats-new-in-flutter-3-50). |
| Zustand | Riverpod 2, `StateNotifier` | Riverpod 3.5 mit Generator, `Notifier` | `StateNotifier` ist nur noch [Altbestand](https://riverpod.dev/docs/3.0_migration). |
| Navigation | Beamer 1.6 | go\_router 18 | Von Flutter [empfohlen](https://docs.flutter.dev/app-architecture/recommendations). Beamer hat seit Oktober 2024 kein Release. |
| Datenbank | Realtime Database | Cloud Firestore | Bessere Abfragen, feinere Regeln, eingebauter Offline-Cache ([Vergleich](https://firebase.google.com/docs/firestore/rtdb-vs-firestore.md)). |
| Serverlogik | keine | Cloud Functions in TypeScript | KI, Tageslimit und Löschen gehören nicht in die App. |
| KI | OpenAI aus der App, OCR auf dem Gerät | Gemini über Vertex AI, hinter einer Function | Die Anbindung läuft in Movies schon, ohne API-Schlüssel. Ein Bildmodell liest auch Handschrift (Issue #43). |
| Modelle | Freezed 2 | Freezed 4 | Bleibt, aber mit echten Typen statt `dynamic`. |
| Übersetzung | flutter\_i18n mit Text-Schlüsseln | `gen_l10n` von Flutter | Fehlende Texte fallen beim Bauen auf, nicht beim Nutzer. |
| Absicherung | keine | App Check, Crashlytics | Fremde Zugriffe und Abstürze werden sichtbar. App Check sperrt den KI-Import für fremde Clients, bei Firestore und Storage beobachtet er zunächst nur. |
| Prüfungen | keine im Repository | GitHub Actions, Codemagic für Releases | Aufteilung wie in Movies. |

### Bewusst verworfen

- **React Native oder nativ (Swift und Kotlin):** Alles müsste neu entstehen, bei nativ doppelt. Keiner der Befunde oben hängt an Flutter.
- **Supabase:** Eine relationale Datenbank passt gut zu Rezepten. Der Umzug von Konten, Bildern und Offline-Sync kostet aber mehr, als er hier bringt. Die Repository-Schicht hält den Weg offen.
- **Eigene lokale Datenbank (Drift):** Firestore puffert auf iOS und Android [bereits offline](https://firebase.google.com/docs/firestore/manage-data/enable-offline.md). Eine zweite Datenhaltung müsste man selbst synchron halten.
- **Clean Architecture mit Use Cases für alles:** Flutter empfiehlt diese Zusatzschicht nur bei komplexer Logik, und Movies kommt ohne sie aus. Rechenlogik liegt als reine Funktion in domain.
- **Riverpods eingebaute Offline-Speicherung:** Sie ist noch [experimentell](https://riverpod.dev/docs/whats_new) und wird nicht gebraucht.
- **Gruppen, Rollen und Einladungen:** In der Praxis teilt man sich einfach ein Konto. Eigene Technik dafür wäre der aufwendigste Teil des Umbaus gewesen, ohne dass sie jemand braucht.

## Datenmodell und Zugriff

Alle Rezepte gehören genau einem Konto und liegen direkt darunter. Paare, Familien oder WGs melden sich auf allen Handys mit demselben Konto an und haben dadurch denselben Bestand.

| Pfad in Firestore | Inhalt |
| --- | --- |
| `users/{uid}` | Anzeigename, Bildpfad |
| `users/{uid}/recipes/{recipeId}` | Das Rezept samt Favoriten-Markierung, siehe unten |
| `users/{uid}/aiUsage/{Tag}` | Zähler für KI-Importe pro Tag, wie in Movies. Nur der Server schreibt. |

Schriftgröße, Aussehen und Sprache speichert jedes Gerät für sich. So kann im selben Konto jeder seine eigene Einstellung haben.

Ein Rezept sieht im Code so aus:

```dart
@freezed
abstract class Recipe with _$Recipe {
  const factory Recipe({
    required RecipeId id,
    required String title,
    @Default('') String description,
    int? servings,
    int? totalMinutes,
    required List<Ingredient> ingredients,
    required List<String> steps,
    @Default({}) Set<Diet> diets,
    @Default([]) List<ImageRef> attachments, // bis zu 8
    ImageRef? cover,
    @Default(false) bool isFavorite,
    Uri? sourceUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int schemaVersion,
  }) = _Recipe;
}

@freezed
abstract class Ingredient with _$Ingredient {
  const factory Ingredient({
    required String name,
    double? quantity,
    String? unit,
    required String rawAmount, // Originaltext, geht nie verloren
  }) = _Ingredient;
}
```

### Lesen und Suchen

Die App abonniert die Rezepte des angemeldeten Kontos. Der Bestand liegt danach im Speicher und im Offline-Cache. Suche, Filter und Sortierung (Issue #4) sind reine Funktionen darauf und lösen keine Abfrage aus. Das trägt bis zu einigen Tausend Rezepten pro Nutzer. Darüber hinaus wäre eine Serversuche nötig.

### Schreiben

Speichern wirkt sofort lokal und wird im Hintergrund übertragen. Eine Anzeige zeigt, was noch nicht synchronisiert ist. Die App schreibt nur die geänderten Felder. Ändert ein Handy den Titel und ein anderes die Zutaten, bleibt deshalb beides erhalten. Nur beim selben Feld gewinnt die letzte Änderung.

### Ein Konto auf mehreren Geräten

Firebase erlaubt beliebig viele gleichzeitige Anmeldungen im selben Konto. Vier Stellen brauchen dabei Aufmerksamkeit:

- **Abmelden** betrifft nur das eigene Handy.
- **Passwort ändern** meldet die anderen Geräte ab. Die App erklärt das vorher und führt dort zur Anmeldung zurück.
- **Konto löschen** löscht die Rezepte für alle. Der Dialog sagt das deutlich und verlangt das Passwort.
- **Das Tageslimit für den Import** gilt für das ganze Konto und fällt deshalb nicht zu knapp aus.

### Zugriffsregeln

- Lesen und schreiben darf nur das Konto, dem die Daten gehören. Das ist dieselbe Regel wie in Movies.
- Die Regeln prüfen auch Pflichtfelder und Typen. Den Zähler für die KI kann die App nicht verändern.
- Die Regeln liegen im Repository und werden im Emulator getestet. Jede Regel hat mindestens einen Test, der verbotenen Zugriff prüft.
- Für Bilder in Cloud Storage gilt dieselbe Regel.

### Bilder

Die App verkleinert Fotos vor dem Upload auf höchstens 1.600 Pixel Kantenlänge und legt ein Vorschaubild mit 400 Pixeln dazu. Listen laden nur die Vorschau. Gespeichert wird der Pfad, nicht die öffentliche Download-URL. Verwaiste Bilder räumt eine Function auf. Gelöschte Rezepte behalten ihr Bild 30 Tage lang, damit „Rückgängig“ wirklich alles wiederherstellt.

### Kosten

Firestore enthält täglich [50.000 Lesevorgänge und 20.000 Schreibvorgänge kostenlos](https://firebase.google.com/docs/firestore/enterprise/pricing). Ein vollständiges Laden von 300 Rezepten kostet 300 Lesevorgänge. Das Freikontingent reicht also für rund 160 vollständige Ladevorgänge am Tag. Ein Budgetalarm gehört trotzdem dazu.

## KI-Import

Der Import wird gebaut wie die KI-Suche in Movies, die dort seit dem 6. Dezember 2026 live ist. Die App ruft eine Cloud Function auf, und die Function fragt Gemini. Modell oder Prompt lassen sich so ohne App-Update tauschen. Genau das fehlt heute: Seit der Modellabschaltung hilft bestehenden Installationen nur ein neues Release.

Die Texterkennung auf dem Gerät entfällt samt dem Paket ML Kit. Die KI sieht das ganze Bild und erkennt so auch Spalten, Überschriften und Handschrift. Drei Wege führen zum selben Ergebnis:

- **Foto oder Screenshot** eines gedruckten Rezepts
- **Handschriftlicher Zettel**, auch auf mehreren Fotos
- **Link** zu einem Rezept im Internet

1. Die App schickt ein oder mehrere ganze Fotos oder einen Link. Fotos werden vorher nur verkleinert, nicht ausgewertet.
2. Die Function prüft Anmeldung und Tageslimit des Kontos.
3. Bei Links ruft die Function die Seite ab und gibt den Inhalt an die KI, samt den strukturierten Rezeptdaten, die viele Kochseiten mitliefern. Sperrt eine Seite den Abruf, schlägt die App einen Screenshot vor.
4. Gemini liest Bild oder Seiteninhalt und antwortet in einem festen JSON-Schema. Unleserliches wird als unsicher gemeldet, nicht geraten.
5. Die Function validiert das Ergebnis. Unsichere Felder werden markiert.
6. Die App öffnet das Ergebnis als Entwurf im Editor. Gespeichert wird erst, wenn der Nutzer zustimmt.

### Aus Movies übernommen

- **Kein Schlüssel:** Die Function meldet sich mit ihrem Dienstkonto bei Vertex AI an. Es gibt also keinen API-Schlüssel, der verloren gehen kann.
- **Einstellungen auf dem Server:** `AI_MODEL`, `AI_LOCATION`, `AI_THINKING_LEVEL` und `AI_DAILY_LIMIT` liegen neben der Function, nicht im Code.
- **Tageslimit:** 30 Importe pro Konto und Tag, derselbe Startwert wie in Movies. Er lässt sich ohne App-Update ändern, falls die Kosten pro Foto höher ausfallen.
- **Doppelte Prüfung:** Gemini antwortet in einem festen Schema, und die Function prüft die Antwort trotzdem noch einmal.
- **Gemeinsames Testbeispiel:** App und Function testen gegen dieselbe Beispielantwort. So fällt sofort auf, wenn beide auseinanderlaufen.
- **Sparsames Protokoll:** Festgehalten werden nur Fehlerart und Dauer, nie Inhalte oder Nutzer-IDs.

### Neu für PlatePal

**Modell:** Startpunkt ist `gemini-3.8-flash` wie in Movies. Geprüft wird es mit 30 echten Beispielen: gedruckt, handschriftlich, Screenshots und Links. Gemessen werden richtig erkannte Zutaten, Mengen und Schritte sowie die Kosten pro Import. Reicht `gemini-3.5-flash-lite` aus, wird es günstiger.

**Zeitlimit:** Movies bricht nach 25 Sekunden ab. Fotos dauern länger, und das Mockup kündigt rund 30 Sekunden an. Der Import bekommt deshalb 60 Sekunden und einen Knopf zum Abbrechen.

**Datenschutz:** Fotos gehen an Google und werden nicht zwingend in der EU verarbeitet, weil das Modell in Movies über den globalen Endpunkt läuft. Das muss in die Datenschutzerklärung. Importfotos löscht der Server nach dem Auslesen, außer der Nutzer hängt sie ans Rezept.

**Warum nicht direkt aus der App?** Firebase AI Logic könnte das mit App Check ebenfalls. Link-Import und Tageslimits brauchen aber ohnehin einen Server, und ein Weg ist leichter zu pflegen als zwei.

**Absicherung beim Link-Import:** Nur öffentliche HTTPS-Adressen, keine internen Netze, mit Größen- und Zeitlimit. Text auf fremden Seiten gilt als Inhalt, nie als Anweisung an das Modell.

## Datenumzug

Alle Daten ziehen an einem Stichtag gemeinsam um. Niemand verliert dabei Rezepte: Wer heute über eine Gruppe fremde Rezepte sieht, bekommt davon einmalig eine eigene Kopie. Danach sind die Konten unabhängig voneinander. Die alte Datenbank bleibt schreibgeschützt als Rückfallebene bestehen.

| Heute | Künftig | Regel |
| --- | --- | --- |
| `users/{uid}/rezepte/{id}` | `users/{uid}/recipes/{id}` | Die Rezept-ID bleibt gleich. |
| A hat B in `gruppe` | Kopie von Bs Rezepten im Konto von A | Nur in dieser Richtung, denn nur A sieht sie heute. Jede Kopie bekommt eine feste ID, damit ein zweiter Lauf nichts doppelt anlegt. |
| `favoriten/{id}` mit Ersteller | `isFavorite` am eigenen Rezept oder an der Kopie | Verweise auf gelöschte Rezepte landen im Protokoll. |
| Menge „200 g“ | 200, Einheit g, Originaltext | Nicht Erkanntes bleibt als Text erhalten. |
| Download-URL des Bildes | Pfad in Cloud Storage | Bilder werden kopiert, auch für Gruppenrezepte. Originale bleiben liegen. |
| `deleted: true` | wird nicht übernommen | Bleibt nur in der Sicherung. |
| kein Erstelldatum | `createdAt` | Wird aus der Rezept-ID berechnet, denn Firebase schreibt den Zeitpunkt in seine automatisch erzeugten IDs. |

Wer sich danach ein Konto teilen will, einigt sich auf eines und meldet sich überall damit an. Am besten eignet sich das Konto, das heute die meisten Mitglieder in seiner Gruppe hat, denn dort liegen nach dem Umzug in der Regel die meisten Rezepte.

### Ablauf

Movies hat mit diesem Verfahren 5 Konten und 929 Dokumente ohne Verlust umgezogen. Das Skript dient als Vorlage, die Zuordnung der Daten ist für PlatePal neu.

1. **Sicherung:** Realtime Database und Bildspeicher vollständig exportieren.
2. **Probelauf im Emulator** mit dem Export. Das Skript ist wiederholbar, erzeugt keine Dubletten und merkt sich zu jedem Dokument die Herkunft.
3. **Trockenlauf mit echten Daten:** Das Skript liest nur und meldet, was es schreiben würde.
4. **3.0.0 in beiden Stores prüfen lassen**, aber noch nicht veröffentlichen. So entsteht nach dem Umzug keine Wartezeit.
5. **Stichtag:** frische Sicherung, alte Datenbank auf nur Lesen, eine noch veröffentlichte Web-Version abschalten, Skript einmal ausführen.
6. **Vollabgleich** aller Rezepte, Kopien, Bilder und Favoriten, dazu eine Stichprobe von 20 Rezepten von Hand. Erst danach wird 3.0.0 freigegeben.
7. **Rückweg:** Bis zur Freigabe genügt es, die alte Datenbank wieder zu öffnen. Danach wird nur noch vorwärts korrigiert, denn neue Rezepte liegen dann in Firestore.

### Wer noch die alte App hat

Die alte App kann nach dem Umzug nichts mehr speichern, und sie meldet das nicht. Weil es keine Zwischenversion gibt, lässt sich das in der alten App selbst nicht mehr ändern. So bleibt der Schaden klein:

- **Lesen geht weiter:** Die alte App zeigt den Stand vom Stichtag. Neue Rezepte aus 3.0.0 erscheinen dort nicht.
- **Hinweis als Rezept:** Direkt nach dem Umzug legt das Skript in jedem alten Konto ein Rezept „Bitte PlatePal aktualisieren“ an. Die alte App zeigt es in der Liste an, ganz ohne Update. In die neuen Daten kommt es nicht.
- **Gemeinsames Konto:** Alle Handys sollten am selben Tag aktualisiert werden.
- **Später aktualisieren ist kein Problem:** Die Anmeldung bleibt gültig, und die umgezogenen Rezepte warten in 3.0.0. Verloren geht nur, was jemand nach dem Stichtag noch in der alten App eingibt.
- **Abschaltung:** Frühestens vier Wochen nach dem Release wird die alte Datenbank gesperrt. Danach lädt die alte App keine Rezepte mehr.

3.0.0 bekommt von Anfang an eine Prüfung der Mindestversion. Beim nächsten großen Umbau kann die App dann selbst zum Update auffordern.

## Fahrplan

Es gibt genau ein Release, und zwar 3.0.0 am Ende von Phase 4. Die Phasen davor sind Bauabschnitte, jeder mit einer prüfbaren Bedingung. Zuerst wird `v2.4.0` in `main` gemergt, damit die Arbeit daran und ihr Verlauf erhalten bleiben. Ein Probe-Merge zeigt nur einen Konflikt, in der pubspec.yaml. Dieser Stand ist der Commit `b2bcddf`. Danach startet `main` nur noch die neue App, und der alte Code dient bis Phase 4 zum Nachschlagen. Übergangslösungen zwischen alt und neu werden nicht gebaut.

## Stand

| Phase | Inhalt | Stand |
| --- | --- | --- |
| 0 | Firebase-Tarif, aktive Regeln und Sicherung klären | Tarif geklärt (Blaze), Rest offen |
| 1 | `v2.4.0` mergen (`b2bcddf`), neues Fundament mit CI | fertig |
| 2 | Firestore, Regeln, Repositories, Bilder, KI-Import, Umzugsskript | gebaut und im Emulator getestet. Firestore, seine Regeln und `recipeImport` sind im echten Projekt aktiv, der Datenumzug ist erledigt |
| 3 | Oberfläche „A Teller“ Screen für Screen | fertig |
| 4 | Test auf echten Geräten, Store-Prüfung, Release 3.0.0 | offen, Ablauf in [release.md](release.md) |
| 5 | Ausbau nach 3.0.0: Teilen, Benachrichtigungen, erzeugte Bilder | offen |

### Offene Issues und ihre Phase

| Phase | Issues |
| --- | --- |
| 1 | #16 Flutter-Update, #25 Tests, #37 Architektur-Doku |
| 2 | #34 langsame Suche, #38 auf Bild-Upload warten, #43 neues KI-Modell |
| 3 | #4 Sortierung, #36 erstes Rezept, #41 Passwort zurücksetzen, #42 falsche Meldung bei Bildauswahl, #45 Listenaufbau |
| 5 | #2 Teilen, #33 Benachrichtigungen, #40 Bilder erzeugen |

## Qualität und Zielwerte

Jeder Pull Request durchläuft in GitHub Actions Analyse, Tests, Regeltests und eine Prüfung der generierten Dateien. Codemagic baut die Releases, beides wie in Movies. `pubspec.lock`, Regeln und CI-Konfiguration liegen im Repository, damit jeder Build nachvollziehbar ist.

| Ebene | Was getestet wird |
| --- | --- |
| Reine Logik | Suche, Filter, Mengen erkennen, Portionen umrechnen |
| Repositories | Lesen, Schreiben und Fehler, mit fake\_cloud\_firestore statt echtem Firebase |
| Zugriffsregeln | Eigene Daten erlaubt, fremde Daten verboten |
| Oberfläche | Die vier Zustände jedes Screens, hell und dunkel, große Schrift |
| Ganze Abläufe | Anmelden, Rezept anlegen, importieren, zweites Gerät im selben Konto, Konto löschen, auf einem Android-Emulator gegen den Firebase-Emulator |
| Datenumzug | Probelauf mit echtem Export samt Abgleich |

Die folgenden Zielwerte sind Vorschläge. Heutige Messwerte gibt es noch nicht, sie werden in Phase 1 auf einem älteren Mittelklasse-Handy erhoben.

| Messgröße | Ziel |
| --- | --- |
| Rezeptliste sichtbar nach App-Start, mit Cache | unter 1,5 Sekunden |
| Suchergebnis nach Tastendruck bei 500 Rezepten | unter 50 Millisekunden, ohne Netz |
| Bilddaten für 20 Listeneinträge | unter 1 MB |
| Sitzungen ohne Absturz | über 99,5 % |

Wie Movies bekommt PlatePal nur eine Firebase-Umgebung, nämlich die echte. Getestet wird im Emulator. Deploys und Datenskripte laufen nur auf ausdrückliche Freigabe.

## Dokumentation

PlatePal bekommt dieselbe Doku-Struktur wie [Movies](https://github.com/Manz2/movies/blob/main/docs/README.md), mit denselben Dateinamen. Wer eine App kennt, findet sich in der anderen zurecht. Heute gibt es in PlatePal nur `README.md` und `CONTRIBUTING.md`.

| Datei | Inhalt | Entsteht in |
| --- | --- | --- |
| `CLAUDE.md` | Arbeitsregeln, Befehle und was ohne Freigabe tabu ist | Phase 1 |
| `docs/README.md` | Einstieg und Regeln für die Doku | Phase 1 |
| `docs/refactoring-plan.md` | Dieser Plan mit Stand je Phase | Phase 1 |
| `docs/adr/` | Eine Datei pro Entscheidung, mit Alternativen und Folgen | ab Phase 1 |
| `01-overview`, `02-structure-and-layers` | Zweck, Systemkontext, Ordner und Schichten | Phase 1 |
| `07-error-handling…`, `08-environments-config-ci`, `09-testing` | Fehler, Umgebung, CI und Tests | Phase 1 |
| `03-data-model`, `04-state-and-data-flow` | Rezeptmodell, Firestore-Schema, Umzug, Live-Daten | Phase 2 |
| `05-external-services`, `06-security-and-multi-tenancy` | Rezeptseiten und Gemini, Zugriffsregeln, mehrere Geräte | Phase 2 |
| `11-ai-import` | KI-Import, das Gegenstück zu `11-ai-search` | Phase 2 |
| `10-performance` | Zielwerte und Messungen | Phase 3 |
| `docs/release.md` | Release für iOS und Android, Notfall-Hotfix | Phase 4 |

Auch die Regeln sind dieselben:

- Text auf Deutsch, Code-Bezeichner auf Englisch, Diagramme als Mermaid.
- Oben in jedem Architekturdokument steht der Stand: geplant, in Umsetzung oder umgesetzt.
- Code und Doku ändern sich im selben Commit.
- Alte Entscheidungen werden nicht umgeschrieben. Eine neue Entscheidung löst sie ab.

Die ersten Entscheidungen übernehmen die Begründungen aus Movies, etwa zu Riverpod, Firestore und Schichten. Neu zu schreiben sind das geteilte Konto statt Gruppen, Bildspeicher und KI-Import.

## Risiken

| Risiko | Gegenmaßnahme |
| --- | --- |
| Daten gehen beim Umzug verloren | Sicherung, wiederholbares Skript, Abgleich pro Nutzer, alte Datenbank bleibt liegen |
| Nutzer bleiben auf alten Versionen | Hinweis-Rezept in der alten App, alte Daten bleiben mindestens vier Wochen lesbar |
| KI-Kosten laufen davon | Tageslimit pro Konto, Budgetalarm |
| Umbau bleibt halb fertig liegen | Kleiner Umfang ohne Gruppen und Web, feste Bedingung je Phase, Ausbau erst nach 3.0.0 |
| Ein KI-Modell wird erneut abgeschaltet | Modellname liegt auf dem Server, die 30 Testbeispiele prüfen den Nachfolger |
| Jemand löscht im geteilten Konto Rezepte oder das ganze Konto | Rückgängig nach dem Löschen, Passwortabfrage und klarer Hinweis beim Konto |
| Alles auf einmal macht Fehler im Release teurer | Vorab über TestFlight und den internen Test bei Google Play mit einer Probekopie der echten Daten nutzen |

## Entscheidungen

Von Erik am 22. Dezember 2026 festgelegt:

- **Vorbild:** Aufbau, KI über Functions und Doku wie in Movies.
- **Oberfläche:** Richtung „A Teller“, ohne Wochenplan.
- **Gruppen:** entfallen komplett. Wer teilt, nutzt gemeinsam ein Konto.
- **Plattformen:** nur Android und iOS. Die Ordner für Web, Windows, Linux und macOS werden entfernt.
- **Release:** alles in einer Version, 3.0.0, mit Merge und einmaligem Datenumzug. Dazwischen darf die App kaputt sein.

Im Plan daraus abgeleitet:

- **Rezepte aus Gruppen:** werden beim Umzug einmalig kopiert, damit niemand etwas verliert.
- **Gelöschte Konten:** Alle Daten des Kontos werden wirklich gelöscht. Kopien, die andere beim Umzug bekommen haben, bleiben dort ohne Namen erhalten. Issue #13 ist damit entschieden.
- **KI-Anbieter:** Gemini, wie in Movies.

## Quellen

- [GPT-3.5 Turbo, Modellseite von OpenAI](https://developers.openai.com/api/docs/models/gpt-3.5-turbo)
- [Änderungen an Cloud Storage for Firebase](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)
- [Firestore und Realtime Database im Vergleich](https://firebase.google.com/docs/firestore/rtdb-vs-firestore.md)
- [Firestore offline](https://firebase.google.com/docs/firestore/manage-data/enable-offline.md) und [Preise](https://firebase.google.com/docs/firestore/enterprise/pricing)
- [Modelle in Firebase AI Logic](https://firebase.google.com/docs/ai-logic/models) und [Sicherheits-Checkliste](https://firebase.google.com/docs/ai-logic/security-checklist)
- [Neu in Flutter 3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50) und [Architekturempfehlungen](https://docs.flutter.dev/app-architecture/recommendations)
- [Neu in Riverpod 3](https://riverpod.dev/docs/whats_new) und [Migration](https://riverpod.dev/docs/3.0_migration)
- [Google Play: Ziel-API](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en-GB_ALL). Updates müssen seit dem 31. August 2026 auf Android 16 (API 36) zielen.
- [Apple: SDK-Vorgaben](https://developer.apple.com/news/upcoming-requirements/?id=04282026a). Uploads brauchen seit dem 28. April 2026 Xcode 26.

Stand der Angaben zu Movies ist der Commit `5750409` vom 8. Dezember 2026: [Architektur](https://github.com/Manz2/movies/tree/main/docs/architecture), [Entscheidungen](https://github.com/Manz2/movies/tree/main/docs/adr), [Refactoring-Plan](https://github.com/Manz2/movies/blob/main/docs/refactoring-plan.md).
