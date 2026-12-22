import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/plate.dart';
import 'auth_widgets.dart';

/// „Schau in dein Postfach“: Teller mit Brief oben, Text und Aktionen unten.
class InboxPage extends StatelessWidget {
  const InboxPage({
    required this.tone,
    required this.title,
    required this.message,
    required this.actions,
    super.key,
  });

  final Tone tone;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final plate = min(340.0, min(size.width - 50, size.height * 0.42));
    return ColorPage(
      tone: tone,
      child: ScrollableFill(
        bottomInset: 16,
        top: Padding(
          padding: const EdgeInsets.only(top: 37, bottom: 24),
          child: Center(
            child: ExcludeSemantics(
              child: EmptyPlate(
                size: plate,
                child: const AppIcon(AppIcons.mail, size: 96, strokeWidth: 1.7),
              ),
            ),
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              AuthTitle(title, size: 40),
              Text(message, style: const TextStyle(fontSize: 19, height: 1.35)),
              const SizedBox.shrink(),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
