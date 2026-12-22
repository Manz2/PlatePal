# 03 – Datenmodell

> **Status:** in Umsetzung. Vertrag für App, Rules, Functions und Umzugsskript.

Jedes Dokument gehört genau einem Konto. Wer gemeinsam kocht, nutzt dasselbe Konto auf mehreren Geräten ([ADR-0002](../adr/0002-geteiltes-konto-statt-gruppen.md)).

## Firestore

### `users/{uid}`
| Feld | Typ | Pflicht |
|---|---|---|
| `displayName` | string, 1 bis 60 Zeichen | ja |
| `photoPath` | string oder null, Storage-Pfad | nein |
| `updatedAt` | timestamp | ja |

### `users/{uid}/recipes/{recipeId}`
| Feld | Typ | Pflicht |
|---|---|---|
| `title` | string, 1 bis 200 Zeichen | ja |
| `description` | string, höchstens 2.000 Zeichen | ja, darf leer sein |
| `servings` | int 1 bis 99 oder null | nein |
| `totalMinutes` | int 0 bis 100.000 oder null | nein |
| `ingredients` | Liste (höchstens 200) aus `{name: string, quantity: number/null, unit: string/null, rawAmount: string}` | ja |
| `steps` | Liste (höchstens 200) aus string | ja |
| `diets` | Liste aus `vegan`, `vegetarian`, `glutenFree` | ja |
| `cover` | `{path, thumbPath}` oder null | nein |
| `attachments` | Liste (höchstens 8) aus `{path, thumbPath}` | ja |
| `isFavorite` | bool | ja |
| `sourceUrl` | string (1 bis 2.000 Zeichen) oder null | nein |
| `createdAt`, `updatedAt` | timestamp | ja |
| `schemaVersion` | int, derzeit 1 | ja |

`rawAmount` ist der Originaltext der Menge und geht nie verloren. Beim Bearbeiten schreibt die App nur geänderte Felder, damit zwei Geräte sich nicht gegenseitig überschreiben.

### `users/{uid}/aiUsage/{yyyy-MM-dd}`
`{count: int, updatedAt: timestamp}`, Tag in `Europe/Berlin`. Schreibt nur die Function, lesen darf der Eigentümer.

### `config/app`
`{minVersionIos: string, minVersionAndroid: string}`. Lesbar für alle, Schreiben nur in der Konsole. Fehlt das Dokument, gilt keine Mindestversion.

### `_rtdbMigration/{id}`
Protokoll des Umzugs. Für Clients gesperrt.

## Cloud Storage
| Pfad | Inhalt |
|---|---|
| `users/{uid}/recipes/{recipeId}/{imageId}.jpg` | Bild, längste Kante 1.600 px |
| `users/{uid}/recipes/{recipeId}/{imageId}_thumb.jpg` | Vorschau, 400 px |
| `users/{uid}/profile/{imageId}.jpg` | Profilbild, 400 px |
| `users/{uid}/imports/{importId}/{n}.jpg` | Fotos für den KI-Import, werden danach gelöscht |

Gespeichert werden Pfade, nie Download-URLs. Zugriff hat nur der Eigentümer; erlaubt sind Bilder bis 10 MB. Neue Bilder warten in einer Warteschlange auf dem Gerät, bis Netz da ist ([ADR-0006](../adr/0006-bilder-in-cloud-storage.md)).

## Umzug aus der Realtime Database
| Alt | Neu |
|---|---|
| `users/{uid}/name` | `users/{uid}.displayName` |
| `users/{uid}/rezepte/{id}` | `users/{uid}/recipes/{id}`, gleiche ID |
| `title`, `description`, `webURL` | `title`, `description`, `sourceUrl` |
| `guideText` | `steps` |
| `ingredients[].amount` | `rawAmount`, dazu `quantity` und `unit`, wenn erkennbar |
| `vegan`, `vegetarisch`, `glutenfrei` | `diets` |
| `image`, `attachments` | `cover`, `attachments` (Dateien kopiert) |
| `favoriten/{id}: ersteller` | `isFavorite` am eigenen Rezept oder an der Kopie |
| `gruppe/{uidB}: true` bei A | Kopie aller Rezepte von B im Konto von A, ID deterministisch aus B und Rezept |
| Rezept-ID (Push-ID) | `createdAt`, aus dem Zeitstempel der ID |
| `deleted: true` | entfällt |
