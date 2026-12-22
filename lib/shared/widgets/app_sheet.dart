import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import '../app_text.dart';
import 'color_page.dart';

/// Öffnet ein Blatt von unten. [builder] liefert die Zeilen unter dem Titel.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> Function(BuildContext context) builder,
  double titleSize = 34,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: AppPalette.ink.withValues(alpha: 0.6),
  builder: (context) => AppSheet(
    tone: AppPalette.of(context).page,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AppText.title(titleSize)),
        ),
        ...builder(context),
      ],
    ),
  ),
);

/// Fläche eines Blatts mit runden oberen Ecken; scrollt, wenn nötig.
class AppSheet extends StatelessWidget {
  const AppSheet({required this.tone, required this.child, super.key});

  static const radius = Radius.circular(36);

  final Tone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: tone.background,
    borderRadius: const BorderRadius.vertical(top: radius),
    clipBehavior: Clip.antiAlias,
    child: ToneScope(
      tone: tone,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          30,
          24,
          28 +
              MediaQuery.paddingOf(context).bottom +
              MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    ),
  );
}
