import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/check_row.dart';
import '../../../../shared/widgets/recipe_text_scale.dart';
import '../../../recipes/domain/recipe.dart';
import '../../../recipes/domain/servings_scaling.dart';
import '../../application/checked_ingredients.dart';

/// Alle Zutaten zum Abhaken; die Haken gelten auch auf der Detailseite.
Future<void> showAllIngredients(
  BuildContext context, {
  required Recipe recipe,
  required int? servings,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context,
    title: l10n.cookAllIngredients,
    builder: (context) => [
      if (servings != null) Text(l10n.cookFor(servings), style: AppText.label),
      Consumer(
        builder: (context, ref, _) {
          final checked = ref.watch(checkedIngredientsProvider(recipe.id));
          return Column(
            children: [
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
        },
      ),
      PillButton(
        label: l10n.close,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
