import 'package:material_ui/material_ui.dart';

import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';

/// Zeile im Profil mit Trennlinie darunter.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.color,
    this.busy = false,
    super.key,
  });

  final AppIcons icon;
  final String label;

  /// Aktueller Wert rechts.
  final String? value;
  final Color? color;

  /// `null` deaktiviert die Zeile.
  final VoidCallback? onTap;

  /// Zeigt rechts einen Ladekreis.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ambient = DefaultTextStyle.of(context).style.color!;
    final foreground = color ?? ambient;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: ambient.withValues(
                  alpha: AppPalette.of(context).isDark ? 0.2 : 0.12,
                ),
                width: 2,
              ),
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              AppIcon(icon, color: foreground),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
              if (value case final value?)
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (busy)
                SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    value: MediaQuery.disableAnimationsOf(context) ? 0.3 : null,
                    strokeWidth: 3,
                    color: foreground,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
