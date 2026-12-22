import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import '../app_text.dart';
import 'app_icon.dart';

/// Aussehen eines [PillButton].
enum PillStyle {
  /// Wichtigste Aktion auf neutralen und hellen Flächen.
  primary,

  /// Wichtigste Aktion auf Rot und Grün.
  white,

  /// Hervorgehobene Aktion, etwa „Jetzt kochen“.
  mustard,

  /// Löschen.
  danger,

  /// Zweite Aktion: nur Rand in der Farbe der Umgebung.
  outline,

  /// Grauer Eintrag in Blättern.
  field,
}

/// Knopf in Pillenform über die volle Breite.
class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.style = PillStyle.primary,
    this.icon,
    this.height = 60,
    this.fontSize = 19,
    this.busy = false,
    this.alignStart = false,
    this.foreground,
    this.horizontalPadding = 22,
    super.key,
  });

  final String label;

  /// `null` deaktiviert den Knopf.
  final VoidCallback? onPressed;
  final PillStyle style;
  final AppIcons? icon;
  final double height;
  final double fontSize;

  /// Zeigt einen Ladekreis und nimmt keine Taps an.
  final bool busy;

  /// Icon und Text linksbündig statt mittig.
  final bool alignStart;

  /// Andere Schriftfarbe als die des Stils.
  final Color? foreground;

  /// Innenabstand links und rechts; kleiner, wo zwei Knöpfe nebeneinander stehen.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ambient =
        DefaultTextStyle.of(context).style.color ?? palette.page.foreground;
    final tone = switch (style) {
      PillStyle.primary => palette.primaryAction,
      PillStyle.white => const Tone(AppPalette.white, AppPalette.ink),
      PillStyle.mustard => AppPalette.mustard,
      PillStyle.danger => AppPalette.tomato,
      PillStyle.outline => Tone(Colors.transparent, ambient),
      PillStyle.field => Tone(palette.field, palette.page.foreground),
    };
    final color = foreground ?? tone.foreground;
    final enabled = onPressed != null && !busy;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null && !busy ? 0.5 : 1,
        child: Material(
          color: tone.background,
          shape: StadiumBorder(
            side: style == PillStyle.outline
                ? BorderSide(color: color, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: alignStart
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    if (busy)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            value: MediaQuery.disableAnimationsOf(context)
                                ? 0.3
                                : null,
                            strokeWidth: 3,
                            color: color,
                          ),
                        ),
                      )
                    else if (icon case final icon?)
                      Padding(
                        padding: EdgeInsets.only(right: alignStart ? 14 : 10),
                        child: AppIcon(icon, color: color),
                      ),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: alignStart
                            ? TextAlign.start
                            : TextAlign.center,
                        style: AppText.button.copyWith(
                          color: color,
                          fontSize: fontSize,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Runder Knopf mit Icon; [label] ist der Name für Screenreader.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 48,
    this.background,
    this.color,
    this.outlined = false,
    this.filledIcon = false,
    this.iconSize = 24,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;

  /// Standard ist der Ton der Navigationsleiste.
  final Color? background;
  final Color? color;

  /// Nur Rand, keine Fläche.
  final bool outlined;
  final bool filledIcon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final foreground =
        color ??
        (outlined
            ? DefaultTextStyle.of(context).style.color!
            : palette.navBar.foreground);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          color: outlined
              ? Colors.transparent
              : background ?? palette.navBar.background,
          shape: CircleBorder(
            side: outlined
                ? BorderSide(color: foreground, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Opacity(
              opacity: onPressed == null ? 0.4 : 1,
              child: SizedBox.square(
                dimension: size,
                child: Center(
                  child: AppIcon(
                    icon,
                    size: iconSize,
                    color: foreground,
                    filled: filledIcon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Unterstrichener Textknopf.
class LinkButton extends StatelessWidget {
  const LinkButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: DefaultTextStyle.of(context).style.color,
              decorationThickness: 2,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Auswahl-Pille (Aussehen, „Passt für“, Sortierung).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.height = 48,
    this.selectedTone,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final double height;

  /// Standard ist der Akzent des Themes.
  final Tone? selectedTone;

  @override
  Widget build(BuildContext context) {
    final tone = selectedTone ?? AppPalette.of(context).accent;
    final ambient = DefaultTextStyle.of(context).style.color!;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? tone.background : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? tone.background : ambient,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppText.label.copyWith(
                        color: selected ? tone.foreground : ambient,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
