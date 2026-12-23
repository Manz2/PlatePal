# 05 – Design-System „A Teller“

> **Status:** in Umsetzung.

Vorlage sind die [Mockups](../mockups/), Entscheidung: [ADR-0009](../adr/0009-design-a-teller.md).

## Palette
Alle Farben stehen in [`AppPalette`](../../lib/shared/app_palette.dart), einer `ThemeExtension` für Hell und Dunkel. Ein `Tone` ist eine Fläche samt lesbarer Schriftfarbe.

| Markenfarbe (in beiden Themes gleich) | Fläche | Schrift |
|---|---|---|
| `tomato` | `#D42F18` | Weiß |
| `spinach` | `#12543A` | Weiß |
| `mustard` | `#F7BE2E` | Tinte `#1B1815` |
| `rose` | `#F6BFCB` | Tinte |
| `sky` | `#9AD4E6` | Tinte |

Seiten nutzen Rollen, die sich im dunklen Theme ändern: `page`, `field`, `accent`, `danger`, `primaryAction`, `navBar`, `navActive`, `mustardPage`, `rosePage`, `skyPage` (mit `skyCard`, `skyDanger`), `recipePage`, `editorHeader`, `lastBand`. Die sechs Farbplätze der Rezeptliste liefert `band(slot)`. Der Platz folgt der Stelle in der sichtbaren Liste (`colorSlotAt`), nicht dem Rezept: So wechseln die Farben bei jeder Sortierung und Suche regelmäßig ab. „Heute“ nimmt die Farbe aus der ungefilterten Liste (`recipeColorSlotsProvider`).

## Schrift
Gabarito, Stile in [`AppText`](../../lib/shared/app_text.dart): `title` (34 bis 64, Gewicht 800), `section` (22), `body` (19), `label` (16), `button` (19).

## Bausteine
Ohne Fachbezug unter [`lib/shared/widgets`](../../lib/shared/widgets):

| Baustein | Zweck |
|---|---|
| `ColorPage`, `ToneScope`, `ScrollableFill` | Farbige Seite samt Schrift- und Systemleistenfarbe; scrollt, wenn es eng wird |
| `showAppSheet`, `AppSheet` | Blatt von unten |
| `PillButton`, `RoundIconButton`, `LinkButton`, `ChoicePill` | Knöpfe und Auswahl |
| `PillField` | Eingabefeld mit Fehlertext |
| `CountStepper` | Minus, Wert, Plus |
| `Plate`, `RecipePlate`, `EmptyPlate`, `StoredImageView` | Teller und Bilder |
| `Notice` | Hinweis an Ort und Stelle |
| `CountdownLine`, `TurningRing` | Frist für „Rückgängig“, Warten auf den Import |
| `RecipeTextScale` | Gewählte Schriftgröße für Rezepttext |
| `AppIcon` | Linien-Icons |

Die Navigationsleiste (`AppNavBar`) liegt in `lib/app`, weil sie die Tabs verdrahtet.

## Regeln
- Screens haben keine festen Farben, nur `AppPalette`. `test/architecture_test.dart` prüft das.
- Keine Snackbars. Rückmeldungen und Fehler stehen dort, wo gehandelt wurde.
- Sichtbare Texte kommen aus den ARB-Dateien.
- Jeder Screen läuft bei 360 × 640 und Textgröße 1,3 ohne Überlauf.
- Tippflächen sind mindestens 48 groß, Knöpfe ohne Text haben ein Label, Überschriften sind als solche markiert.
- Bei reduzierter Bewegung stehen Animationen still.
- Geprüft wird mit Widget-Tests und Bildvergleichen (Goldens) in Hell und Dunkel.
