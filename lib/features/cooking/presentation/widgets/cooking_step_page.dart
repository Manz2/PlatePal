import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/recipe_text_scale.dart';
import '../../../recipes/domain/recipe.dart';
import '../../../recipes/domain/servings_scaling.dart';
import '../../domain/step_ingredients.dart';
import 'all_ingredients_sheet.dart';

/// Ein Schritt in großer Schrift mit den Zutaten, die er braucht.
class CookingStepPage extends StatelessWidget {
  const CookingStepPage({
    required this.recipe,
    required this.servings,
    required this.step,
    required this.besidePlate,
    super.key,
  });

  final Recipe recipe;
  final int? servings;
  final String step;

  /// Rechts unten liegt der Teller: Die Zutaten bleiben links davon.
  final bool besidePlate;

  /// Lange Schritte stehen kleiner da, damit weniger gescrollt wird.
  static TextStyle _styleOf(String step) {
    final size = switch (step.length) {
      <= 110 => 38.0,
      <= 220 => 30.0,
      _ => 25.0,
    };
    return AppText.title(size).copyWith(height: size == 38 ? 1.06 : 1.2);
  }

  /// Höhe des Schritttexts bei [width] und der Schriftgröße von [context].
  static double textHeight(BuildContext context, String step, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: step,
        style: DefaultTextStyle.of(context).style.merge(_styleOf(step)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final found = ingredientsInStep(step, recipe.ingredients);
    final width = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: double.infinity,
                minHeight: besidePlate
                    ? math.min(242, constraints.maxHeight * 0.52)
                    : 0,
              ),
              child: RecipeTextScale(child: Text(step, style: _styleOf(step))),
            ),
            const SizedBox(height: 26),
            if (recipe.ingredients.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: besidePlate ? width / 2 : double.infinity,
                ),
                child: _tint(
                  context,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (found.isNotEmpty) ...[
                        Semantics(
                          header: true,
                          child: Text(
                            servings == null
                                ? l10n.recipeIngredients
                                : l10n.cookFor(servings!),
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final index in found)
                          RecipeTextScale(
                            child: Text(
                              _line(recipe.ingredients[index], l10n.localeName),
                              style: const TextStyle(fontSize: 19, height: 1.3),
                            ),
                          ),
                      ],
                      // Der Text schließt links mit den Zutaten ab.
                      Transform.translate(
                        offset: const Offset(-4, 0),
                        child: LinkButton(
                          label: l10n.cookAllIngredients,
                          onPressed: () => unawaited(
                            showAllIngredients(
                              context,
                              recipe: recipe,
                              servings: servings,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _line(Ingredient ingredient, String locale) {
    final amount = formatAmount(
      ingredient,
      from: recipe.servings,
      to: servings,
      locale: locale,
    );
    return '$amount ${ingredient.name}'.trim();
  }

  /// Im Dunkeln stehen nur die Schritte in Gelb.
  Widget _tint(BuildContext context, Widget child) => DefaultTextStyle.merge(
    style: TextStyle(color: AppPalette.of(context).page.foreground),
    child: child,
  );
}
