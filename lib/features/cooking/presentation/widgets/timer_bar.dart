import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/duration_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../application/cooking_timer_notifier.dart';
import '../../domain/step_duration.dart';
import 'timer_sheet.dart';

/// Timer im Kochmodus: Angebot zum Schritt, laufende Zeit oder „Zeit ist um“.
class TimerBar extends ConsumerWidget {
  const TimerBar({required this.step, super.key});

  final String step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final timer = ref.watch(cookingTimerProvider);
    final notifier = ref.read(cookingTimerProvider.notifier);
    if (timer == null) {
      final duration = parseStepDuration(step);
      return Align(
        alignment: Alignment.centerLeft,
        child: _TimerPill(
          tone: palette.navBar,
          text: duration == null
              ? l10n.cookTimerSet
              : l10n.cookTimerStartFor(durationText(l10n, duration)),
          onTap: () async {
            final chosen = duration ?? await showTimerSheet(context);
            if (chosen != null) notifier.start(chosen);
          },
        ),
      );
    }
    if (timer.isOver) {
      return Semantics(
        liveRegion: true,
        child: _TimerPill(
          tone: AppPalette.tomato,
          text: l10n.cookTimerDone,
          prominent: true,
          onStop: notifier.stop,
        ),
      );
    }
    final time = countdownText(timer.remaining);
    return Align(
      alignment: Alignment.centerLeft,
      child: _TimerPill(
        tone: palette.navBar,
        text: time,
        semanticText: l10n.cookTimerRemaining(time),
        onStop: notifier.stop,
      ),
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({
    required this.tone,
    required this.text,
    this.semanticText,
    this.prominent = false,
    this.onTap,
    this.onStop,
  });

  final Tone tone;
  final String text;
  final String? semanticText;

  /// Über die volle Breite und größer.
  final bool prominent;
  final FutureOr<void> Function()? onTap;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap == null ? null : true,
    child: Material(
      color: tone.background,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: prominent ? 64 : 54),
          child: Padding(
            padding: EdgeInsets.only(left: 20, right: onStop == null ? 20 : 4),
            child: Row(
              mainAxisSize: prominent ? MainAxisSize.max : MainAxisSize.min,
              children: [
                AppIcon(AppIcons.timer, color: tone.foreground),
                const SizedBox(width: 10),
                Flexible(
                  fit: prominent ? FlexFit.tight : FlexFit.loose,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      text,
                      semanticsLabel: semanticText,
                      style: TextStyle(
                        color: tone.foreground,
                        fontSize: prominent || onStop != null ? 24 : 18,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                if (onStop != null) ...[
                  const SizedBox(width: 6),
                  RoundIconButton(
                    icon: AppIcons.close,
                    label: AppLocalizations.of(context).cookTimerStop,
                    onPressed: onStop,
                    background: Colors.transparent,
                    color: tone.foreground,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
