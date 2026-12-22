import 'package:material_ui/material_ui.dart';

/// Schriftstile von „A Teller“. Farbe kommt von der Umgebung.
abstract final class AppText {
  static const family = 'Gabarito';

  /// Seitentitel; [size] zwischen 34 und 64.
  static TextStyle title([double size = 40]) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: -0.02 * size,
  );

  /// Überschrift eines Abschnitts.
  static TextStyle section([double size = 22]) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w800, height: 1.15);

  static const body = TextStyle(fontSize: 19, height: 1.35);
  static const label = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const button = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
}
