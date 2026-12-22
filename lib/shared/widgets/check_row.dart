import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import 'app_icon.dart';

/// Zeile zum Abhaken mit rundem Kästchen, Text und Wert am rechten Rand.
class CheckRow extends StatelessWidget {
  const CheckRow({
    required this.label,
    required this.checked,
    required this.onTap,
    this.value = '',
    super.key,
  });

  final String label;
  final String value;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppPalette.of(context).accent.background;
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(25),
          child: Opacity(
            opacity: checked ? 0.55 : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: 19,
                  height: 1.25,
                  decoration: checked ? TextDecoration.lineThrough : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    spacing: 14,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accent, width: 2),
                        ),
                        child: checked
                            ? AppIcon(
                                AppIcons.check,
                                size: 18,
                                strokeWidth: 3,
                                color: accent,
                              )
                            : null,
                      ),
                      Expanded(child: Text(label)),
                      if (value.isNotEmpty)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.38,
                          ),
                          child: Text(
                            value,
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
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
