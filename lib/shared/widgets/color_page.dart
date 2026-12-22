import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';

/// Systemleisten passend zur Farbe hinter ihnen.
SystemUiOverlayStyle overlayStyleFor(Color background) {
  final dark =
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
  final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
  return base.copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: dark
        ? Brightness.light
        : Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );
}

/// Grundgerüst jeder Seite: farbige Fläche, passende Schrift-, Icon- und
/// Systemleistenfarbe. [child] füllt den ganzen Schirm und achtet selbst auf
/// die Ränder (`MediaQuery.paddingOf`).
class ColorPage extends StatelessWidget {
  const ColorPage({
    required this.tone,
    required this.child,
    this.overlayBackground,
    this.resizeToAvoidBottomInset = true,
    super.key,
  });

  final Tone tone;
  final Widget child;

  /// Farbe hinter der Statusleiste, wenn sie von [tone] abweicht.
  final Color? overlayBackground;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: overlayStyleFor(overlayBackground ?? tone.background),
    child: Scaffold(
      backgroundColor: tone.background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: ToneScope(tone: tone, child: child),
    ),
  );
}

/// Setzt Schrift- und Icon-Farbe für eine Fläche in [tone].
class ToneScope extends StatelessWidget {
  const ToneScope({required this.tone, required this.child, super.key});

  final Tone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: TextStyle(color: tone.foreground),
    child: IconTheme.merge(
      data: IconThemeData(color: tone.foreground),
      child: child,
    ),
  );
}

/// Seite mit Inhalt oben und Aktionen unten. Passt beides nicht auf den Schirm
/// (kleines Handy, große Schrift, Tastatur), scrollt die ganze Seite.
class ScrollableFill extends StatelessWidget {
  const ScrollableFill({
    required this.top,
    this.bottom,
    this.bottomInset = 28,
    super.key,
  });

  /// Platz, den die schwebende Navigationsleiste braucht.
  static const navBarInset = 112.0;

  final Widget top;
  final Widget? bottom;

  /// Abstand unter [bottom]; auf Tabs [navBarInset].
  final double bottomInset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.maxHeight,
          minWidth: constraints.maxWidth,
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [top, ?bottom],
            ),
          ),
        ),
      ),
    ),
  );
}
