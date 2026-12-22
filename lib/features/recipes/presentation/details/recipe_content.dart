import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/check_row.dart';
import '../../../../shared/widgets/count_stepper.dart';
import '../../../../shared/widgets/plate.dart';
import '../../../../shared/widgets/recipe_text_scale.dart';
import '../../../cooking/application/checked_ingredients.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_link.dart';
import '../../domain/servings_scaling.dart';
import 'recipe_images.dart';
import 'source_link.dart';

/// Zutaten, Zubereitung, Webseite und Bilder. Leere Abschnitte fehlen.
class RecipeContent extends StatelessWidget {
  const RecipeContent({
    required this.recipe,
    required this.servings,
    required this.onServingsChanged,
    super.key,
  });

  final Recipe recipe;

  /// Gewählte Portionen; `null`, wenn das Rezept keine Angabe hat.
  final int? servings;
  final ValueChanged<int> onServingsChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 26,
    children: [
      if (recipe.ingredients.isNotEmpty)
        _Ingredients(
          recipe: recipe,
          servings: servings,
          onServingsChanged: onServingsChanged,
        ),
      if (recipe.steps.isNotEmpty) _Steps(steps: recipe.steps),
      if (parseWebLink(recipe.sourceUrl ?? '') case final uri?)
        SourceLink(uri: uri),
      if (recipe.attachments.isNotEmpty) _Attachments(recipe: recipe),
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: AppText.section(26)));
}

class _Ingredients extends ConsumerWidget {
  const _Ingredients({
    required this.recipe,
    required this.servings,
    required this.onServingsChanged,
  });

  final Recipe recipe;
  final int? servings;
  final ValueChanged<int> onServingsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final checked = ref.watch(checkedIngredientsProvider(recipe.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 10,
          children: [
            _Heading(l10n.recipeIngredients),
            if (servings case final count?)
              CountStepper(
                label: l10n.portions(count),
                decreaseLabel: l10n.portionsLess,
                increaseLabel: l10n.portionsMore,
                color: AppPalette.of(context).accent.background,
                onDecrease: count > 1
                    ? () => onServingsChanged(count - 1)
                    : null,
                onIncrease: count < Recipe.maxServings
                    ? () => onServingsChanged(count + 1)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (final (index, ingredient) in recipe.ingredients.indexed)
          RecipeTextScale(
            child: CheckRow(
              label: ingredient.name,
              value: formatAmount(
                ingredient,
                from: recipe.servings,
                to: servings,
                locale: l10n.localeName,
              ),
              checked: checked.contains(index),
              onTap: () => ref
                  .read(checkedIngredientsProvider(recipe.id).notifier)
                  .toggle(index),
            ),
          ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Heading(AppLocalizations.of(context).recipeSteps),
      const SizedBox(height: 16),
      RecipeTextScale(
        child: Builder(
          builder: (context) => Column(
            spacing: 18,
            children: [
              for (final (index, step) in steps.indexed)
                MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.textScalerOf(context)
                            .scale(steps.length > 9 ? 48 : 42),
                        child: Text(
                          '${index + 1}',
                          style: AppText.section(28).copyWith(
                            height: 0.95,
                            color: AppPalette.of(context).accent.background,
                          ),
                        ),
                      ),
                      Expanded(child: Text(step, style: AppText.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Attachments extends StatelessWidget {
  const _Attachments({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l10n.recipePhotos),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, image) in recipe.attachments.indexed)
              Semantics(
                button: true,
                label: l10n.recipePhotoLabel(
                  attachmentPosition(recipe, index) + 1,
                ),
                child: GestureDetector(
                  onTap: () => context.push(
                    Routes.recipePhotos(
                      recipe.id,
                      start: attachmentPosition(recipe, index),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox.square(
                      dimension: 100,
                      child: StoredImageView(path: image.thumbPath),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
