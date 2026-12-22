import 'package:material_ui/material_ui.dart';

/// Farbe einer Fläche samt lesbarer Schriftfarbe darauf.
@immutable
class Tone {
  const Tone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

/// Farben von „A Teller“ (docs/architecture/05-design-system.md). Screens
/// nehmen Farben nur von hier, nie als feste Werte.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.page,
    required this.field,
    required this.accent,
    required this.danger,
    required this.primaryAction,
    required this.navBar,
    required this.navActive,
    required this.mustardPage,
    required this.rosePage,
    required this.skyPage,
    required this.skyCard,
    required this.skyDanger,
    required this.recipePage,
    required this.editorHeader,
    required this.lastBand,
  });

  static const ink = Color(0xFF1B1815);
  static const white = Color(0xFFFFFFFF);
  static const cream = Color(0xFFF7F1EA);

  /// Feste Markenflächen, in Hell und Dunkel gleich.
  static const tomato = Tone(Color(0xFFD42F18), white);
  static const spinach = Tone(Color(0xFF12543A), white);
  static const mustard = Tone(Color(0xFFF7BE2E), ink);
  static const rose = Tone(Color(0xFFF6BFCB), ink);
  static const sky = Tone(Color(0xFF9AD4E6), ink);

  /// Zettel als Platzhalter für Fotos handgeschriebener Rezepte.
  static const note = Tone(Color(0xFFFFF3C9), Color(0xFF2A3C86));

  static const light = AppPalette(
    brightness: Brightness.light,
    page: Tone(white, ink),
    field: Color(0xFFEFEDEA),
    accent: Tone(Color(0xFF12543A), white),
    danger: Color(0xFFD42F18),
    primaryAction: Tone(ink, white),
    navBar: Tone(white, ink),
    navActive: Tone(ink, white),
    mustardPage: mustard,
    rosePage: rose,
    skyPage: sky,
    skyCard: white,
    skyDanger: Color(0xFF8F1606),
    recipePage: spinach,
    editorHeader: tomato,
    lastBand: Tone(white, ink),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    page: Tone(Color(0xFF1E1A17), cream),
    field: Color(0xFF302924),
    accent: Tone(Color(0xFF7CCB9E), ink),
    danger: Color(0xFFFF8F79),
    primaryAction: Tone(Color(0xFFF7BE2E), ink),
    navBar: Tone(Color(0xFF302924), cream),
    navActive: Tone(Color(0xFFF7BE2E), ink),
    mustardPage: Tone(Color(0xFF1E1A17), Color(0xFFF7BE2E)),
    rosePage: Tone(Color(0xFF4A1F2C), cream),
    skyPage: Tone(Color(0xFF12323D), cream),
    skyCard: Color(0xFF1D4957),
    skyDanger: Color(0xFFFFA796),
    recipePage: Tone(Color(0xFF0C3B28), white),
    editorHeader: Tone(Color(0xFF8A2010), white),
    lastBand: Tone(Color(0xFF1E1A17), cream),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>()!;

  final Brightness brightness;

  /// Neutrale Seite und Blätter.
  final Tone page;

  /// Eingabefelder und graue Knöpfe auf [page].
  final Color field;

  /// Auswahl, Häkchen und Schrittnummern auf [page].
  final Tone accent;

  /// Löschen und Fehlertexte auf [page].
  final Color danger;

  /// Wichtigster Knopf.
  final Tone primaryAction;

  final Tone navBar;
  final Tone navActive;

  /// Kochmodus, Postfach, keine Verbindung.
  final Tone mustardPage;

  /// Favoriten.
  final Tone rosePage;

  /// Profil und Name.
  final Tone skyPage;
  final Color skyCard;
  final Color skyDanger;

  /// Rezeptdetails.
  final Tone recipePage;

  /// Kopf des Editors.
  final Tone editorHeader;

  /// Der neutrale sechste Farbplatz in der Rezeptliste.
  final Tone lastBand;

  bool get isDark => brightness == Brightness.dark;

  /// Farbe zum Farbplatz eines Rezepts (`recipeColorSlotsProvider`).
  Tone band(int slot) =>
      [spinach, mustard, rose, tomato, sky, lastBand][slot % 6];

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
