import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/plate.dart';
import '../../domain/recipe.dart';

/// Farbiges Band eines Rezepts mit angeschnittenem Teller.
class RecipeBand extends StatelessWidget {
  const RecipeBand({
    required this.recipe,
    required this.tone,
    required this.isPending,
    super.key,
  });

  static const _plateSize = 168.0;

  /// Alle Bänder sind gleich hoch, damit lange Listen flüssig scrollen.
  static double heightOf(BuildContext context) =>
      122 * math.max(1, MediaQuery.textScalerOf(context).scale(15) / 15);

  final Recipe recipe;
  final Tone tone;

  /// Zeigt „Wartet auf Netz“ statt der Beschreibung.
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context);
    // Sichtbarer Teil des Tellers; auf schmalen Schirmen bleibt mehr für Text.
    final plateWidth = math.min(
      _plateSize - 14,
      MediaQuery.sizeOf(context).width * 0.4,
    );
    return Semantics(
      button: true,
      child: Material(
        color: tone.background,
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: () => context.push(Routes.recipe(recipe.id)),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: tone.foreground),
            child: Stack(
              children: [
                Positioned(
                  right: plateWidth - _plateSize,
                  top: (height - _plateSize) / 2,
                  child: RecipePlate(cover: recipe.cover, size: _plateSize),
                ),
                Positioned.fill(
                  left: 24,
                  right: plateWidth + 16,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        recipe.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isPending)
                        _Waiting(color: tone.foreground)
                      else if (recipe.description.isNotEmpty)
                        Text(
                          recipe.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, height: 1.25),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      AppIcon(AppIcons.cloud, size: 20, color: color),
      Flexible(
        child: Text(
          AppLocalizations.of(context).pendingWaiting,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
