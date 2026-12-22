import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import '../app_text.dart';
import 'app_icon.dart';
import 'buttons.dart';
import 'color_page.dart';
import 'plate.dart';

/// Ganze Seite für „lädt“, „nicht gefunden“ und Fehler: leerer Teller, Text
/// und höchstens eine Aktion.
class MessagePage extends StatelessWidget {
  const MessagePage({
    required this.tone,
    required this.icon,
    required this.message,
    required this.backLabel,
    required this.onBack,
    this.backIcon = AppIcons.back,
    this.actionLabel,
    this.onAction,
    this.actionStyle = PillStyle.mustard,
    super.key,
  });

  final Tone tone;
  final AppIcons icon;
  final String message;
  final AppIcons backIcon;
  final String backLabel;
  final VoidCallback onBack;
  final String? actionLabel;
  final VoidCallback? onAction;
  final PillStyle actionStyle;

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: tone,
    child: ScrollableFill(
      top: Padding(
        padding: const EdgeInsets.fromLTRB(20, 9, 20, 24),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: backIcon,
                label: backLabel,
                onPressed: onBack,
                background: AppPalette.white,
                color: AppPalette.ink,
              ),
            ),
            const SizedBox(height: 28),
            EmptyPlate(
              size: (MediaQuery.sizeOf(context).width * 0.72).clamp(160, 300),
              child: AppIcon(icon, size: 84, strokeWidth: 1.5),
            ),
          ],
        ),
      ),
      bottom: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(message, style: AppText.body),
            ),
            if (actionLabel case final label?)
              PillButton(label: label, onPressed: onAction, style: actionStyle),
          ],
        ),
      ),
    ),
  );
}
