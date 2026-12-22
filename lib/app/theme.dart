import 'package:material_ui/material_ui.dart';

import '../core/settings/device_settings.dart';
import '../shared/app_palette.dart';
import '../shared/app_text.dart';

/// Themes der App: „A Teller“ in Hell und Dunkel.
abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);

  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeMode modeFor(Appearance appearance) => switch (appearance) {
    Appearance.system => ThemeMode.system,
    Appearance.light => ThemeMode.light,
    Appearance.dark => ThemeMode.dark,
  };

  static ThemeData _build(AppPalette palette) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.spinach.background,
          brightness: palette.brightness,
        ).copyWith(
          surface: palette.page.background,
          onSurface: palette.page.foreground,
          primary: palette.accent.background,
          onPrimary: palette.accent.foreground,
          error: palette.danger,
        );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: AppText.family,
      scaffoldBackgroundColor: palette.page.background,
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppPalette.tomato.background,
        selectionColor: AppPalette.mustard.background.withValues(alpha: 0.5),
        selectionHandleColor: AppPalette.tomato.background,
      ),
      extensions: [palette],
    );
  }
}
