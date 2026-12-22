import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';

/// „Gespeichert, wartet auf Netz“. Erscheint erst nach [delay], damit sie mit
/// Netz nicht bei jeder Änderung aufblitzt.
class PendingPill extends StatefulWidget {
  const PendingPill({required this.pending, super.key});

  static const delay = Duration(seconds: 2);

  final bool pending;

  @override
  State<PendingPill> createState() => _PendingPillState();
}

class _PendingPillState extends State<PendingPill> {
  Timer? _timer;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(PendingPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pending != widget.pending) _update();
  }

  void _update() {
    _timer?.cancel();
    _visible = false;
    if (!widget.pending) return;
    _timer = Timer(PendingPill.delay, () => setState(() => _visible = true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        liveRegion: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: AppPalette.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              const AppIcon(AppIcons.cloud, color: AppPalette.ink),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).recipeSavedPending,
                  style: AppText.label.copyWith(
                    color: AppPalette.ink,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
