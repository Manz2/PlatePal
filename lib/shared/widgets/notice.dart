import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';

/// Hinweis oder Fehler direkt an der Stelle, an der gehandelt wurde.
/// Ersetzt Snackbars. Screenreader lesen ihn beim Erscheinen vor.
class Notice extends StatelessWidget {
  const Notice({required this.message, this.title, super.key});

  final String? title;
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppPalette.mustard.background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: AppPalette.mustard.foreground,
          fontSize: 18,
          height: 1.3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title case final title?)
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              message,
              style: title == null
                  ? const TextStyle(fontWeight: FontWeight.w600)
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}
