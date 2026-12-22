import 'package:material_ui/material_ui.dart';

import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';

/// Regler für die Schriftgröße der Rezepte mit Mustertext.
class FontSizeCard extends StatefulWidget {
  const FontSizeCard({required this.value, required this.onChanged, super.key});

  /// Gespeicherte Größe.
  final double value;

  /// Kommt erst beim Loslassen.
  final ValueChanged<double> onChanged;

  @override
  State<FontSizeCard> createState() => _FontSizeCardState();
}

class _FontSizeCardState extends State<FontSizeCard> {
  /// Größe während des Ziehens.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final foreground = DefaultTextStyle.of(context).style.color!;
    final size = _dragged ?? widget.value;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      decoration: BoxDecoration(
        color: palette.skyCard,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            l10n.profileFontSample,
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w600),
          ),
          Row(
            spacing: 14,
            children: [
              const _Letter(16),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 6,
                    padding: EdgeInsets.zero,
                    activeTrackColor: AppPalette.tomato.background,
                    inactiveTrackColor: foreground.withValues(alpha: 0.2),
                    thumbColor: AppPalette.tomato.background,
                    overlayColor: AppPalette.tomato.background.withValues(
                      alpha: 0.15,
                    ),
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                    showValueIndicator: ShowValueIndicator.never,
                  ),
                  child: MergeSemantics(
                    child: Semantics(
                      label: l10n.profileFontSize,
                      child: SizedBox(
                        height: 48,
                        child: Slider(
                          value: size,
                          min: DeviceSettings.minFontSize,
                          max: DeviceSettings.maxFontSize,
                          divisions:
                              (DeviceSettings.maxFontSize -
                                      DeviceSettings.minFontSize)
                                  .round(),
                          semanticFormatterCallback: (value) =>
                              '${value.round()}',
                          onChanged: (value) =>
                              setState(() => _dragged = value),
                          onChangeEnd: (value) {
                            setState(() => _dragged = null);
                            widget.onChanged(value);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const _Letter(28),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kleines und großes A an den Enden des Reglers.
class _Letter extends StatelessWidget {
  const _Letter(this.size);

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      'A',
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w700),
    ),
  );
}
