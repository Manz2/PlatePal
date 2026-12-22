import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/count_stepper.dart';

/// Fragt die Dauer in Minuten ab; `null`, wenn das Blatt ohne „Los“ zugeht.
Future<Duration?> showTimerSheet(BuildContext context) => showAppSheet(
  context,
  title: AppLocalizations.of(context).cookTimerSet,
  builder: (_) => const [_TimerForm()],
);

class _TimerForm extends StatefulWidget {
  const _TimerForm();

  @override
  State<_TimerForm> createState() => _TimerFormState();
}

class _TimerFormState extends State<_TimerForm> {
  static const _max = 24 * 60;

  var _minutes = 5;

  void _change(int by) => setState(() => _minutes += by);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Center(
          child: CountStepper(
            label: l10n.minutes(_minutes),
            decreaseLabel: l10n.cookTimerLess,
            increaseLabel: l10n.cookTimerMore,
            onDecrease: _minutes > 1 ? () => _change(-1) : null,
            onIncrease: _minutes < _max ? () => _change(1) : null,
          ),
        ),
        PillButton(
          label: l10n.cookTimerStart,
          icon: AppIcons.timer,
          onPressed: () => Navigator.pop(context, Duration(minutes: _minutes)),
        ),
      ],
    );
  }
}
