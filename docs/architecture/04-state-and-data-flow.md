# 04 – State & Datenfluss

> **Status:** in Umsetzung.

## Riverpod als State und DI
Alle Abhängigkeiten und aller Zustand laufen über Riverpod-Provider mit Generator (`@riverpod`), wie in Movies. Singletons gibt es nicht.

| Art | Form | Beispiel |
|---|---|---|
| Abhängigkeit | Funktions-Provider mit `keepAlive` | `firestoreProvider`, `imageStoreProvider`, `recipesRepositoryProvider` |
| Live-Daten | `Stream`-Provider | `recipesProvider`, `userProfileProvider`, `pendingImagesProvider` |
| Abgeleitetes | eigener Provider, nie im Widget gerechnet | `recipeProvider(id)`, `recipeColorSlotsProvider` |
| Aktionen | `Notifier` in `application/` | `recipeActionsProvider`, `profileActionsProvider`, `accountActionsProvider` |
| Geräte-Einstellungen | `Notifier` über `SharedPreferencesWithCache` | `deviceSettingsProvider` |

Reiner Bedienzustand (Textfelder, offenes Blatt, Regler beim Ziehen) bleibt im Widget.

```mermaid
flowchart TB
  auth[authStateProvider] --> uid[currentUidProvider]
  closing[sessionClosingProvider] --> uid
  uid --> recipes[recipesProvider]
  uid --> profile[userProfileProvider]
  uid --> actions[recipeActionsProvider<br/>profileActionsProvider]
  auth --> destination[authDestinationProvider]
  destination --> gate[appGateProvider]
  profile --> gate
  closing --> gate
  gate --> router[routerProvider]
```

## Mandantenregel
Alles Nutzerbezogene hängt an `currentUidProvider`. Ohne Konto liefern die Lese-Provider leer oder `null`. `recipesProvider` ist nicht `keepAlive`, sonst zeigte er einem neuen Konto beim Laden den alten Stand. Geräte-Einstellungen (Aussehen, Sprache, Schriftgröße, Sortierung) gelten unabhängig vom Konto.

## Schreiben
Schreibende Repository-Methoden wirken sofort auf die Streams, auch ohne Netz. Ihr Future endet erst mit der Bestätigung des Servers, deshalb wartet die UI nicht darauf. Lehnt der Server ab, trägt der Zustand der Aktion den Fehler, und er erscheint als Hinweis an der Stelle, an der gehandelt wurde.

Bilder gehen zuerst in den `ImageStore`, der sie lokal ablegt und später hochlädt ([ADR-0006](../adr/0006-bilder-in-cloud-storage.md)). Ins Dokument kommt nur der Pfad.

## Abmelden und Account löschen
`accountActionsProvider` steuert beides:

1. Abmelden wartet, bis Firestore alle Änderungen bestätigt hat und kein Bild mehr wartet. Dauert das länger als 10 Sekunden, bleibt die Sitzung bestehen, bis die Person „Trotzdem abmelden“ wählt. Account löschen meldet stattdessen mit dem Passwort erneut an.
2. `sessionClosingProvider` setzt `currentUidProvider` auf `null`, damit alle Listener enden.
3. Offline-Cache und Bilder auf dem Gerät werden gelöscht, dann wird abgemeldet (beim Löschen zuerst das Konto entfernt).

`imageStoreProvider` gehört zum Konto, deshalb wird die Instanz vor Schritt 2 gelesen.

## Navigation
`appGateProvider` fasst Anmeldung, E-Mail-Bestätigung und Profil zusammen, `go_router` leitet danach um. Screens navigieren nach Anmelden und Abmelden nicht selbst. Während die Sitzung schließt, bleibt die App stehen. Routen tragen nur IDs und Parameter ([`routes.dart`](../../lib/app/routes.dart)).
