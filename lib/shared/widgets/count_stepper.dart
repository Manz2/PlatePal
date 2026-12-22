import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'buttons.dart';

/// Minus, Wert, Plus. Für Portionen auf Details und im Editor.
class CountStepper extends StatelessWidget {
  const CountStepper({
    required this.label,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onDecrease,
    required this.onIncrease,
    this.color,
    super.key,
  });

  /// Sichtbarer Wert, etwa „2 Portionen“.
  final String label;
  final String decreaseLabel;
  final String increaseLabel;

  /// `null` am unteren Ende.
  final VoidCallback? onDecrease;

  /// `null` am oberen Ende.
  final VoidCallback? onIncrease;

  /// Farbe der Knöpfe; Standard ist die der Umgebung.
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      RoundIconButton(
        icon: AppIcons.minus,
        label: decreaseLabel,
        onPressed: onDecrease,
        outlined: true,
        color: color,
        iconSize: 22,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 112),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Semantics(
            liveRegion: true,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
      RoundIconButton(
        icon: AppIcons.plus,
        label: increaseLabel,
        onPressed: onIncrease,
        outlined: true,
        color: color,
        iconSize: 22,
      ),
    ],
  );
}
