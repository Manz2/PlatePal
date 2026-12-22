import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/duration_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/notice.dart';
import '../../../../shared/widgets/plate.dart';
import '../../../../shared/widgets/recipe_text_scale.dart';
import '../../application/recipe_actions.dart';
import '../../domain/recipe.dart';
import 'pending_pill.dart';
import 'recipe_images.dart';

/// Kopf der Detailseite: angeschnittener Teller, Knöpfe, Name und Eckdaten.
class RecipeHeader extends ConsumerWidget {
  const RecipeHeader({
    required this.recipe,
    required this.onBack,
    required this.onMenu,
    super.key,
  });

  final Recipe recipe;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final plateSize = (width * 430 / 390).clamp(0.0, 560.0);
    final plateTop = safeTop - 47 - plateSize * 96 / 430;
    final failed = ref.watch(
      recipeActionsProvider.select((state) => state.failure != null),
    );
    final facts = [
      if (recipe.totalMinutes case final minutes? when minutes > 0)
        durationText(l10n, Duration(minutes: minutes)),
      for (final diet in Diet.values)
        if (recipe.diets.contains(diet))
          switch (diet) {
            Diet.vegan => l10n.dietVegan,
            Diet.vegetarian => l10n.dietVegetarian,
            Diet.glutenFree => l10n.dietGlutenFree,
          },
    ];
    final plate = RecipePlate(cover: recipe.cover, size: plateSize);
    return Stack(
      children: [
        Positioned(
          left: (width - plateSize) / 2,
          top: plateTop,
          child: recipeImages(recipe).isEmpty
              ? plate
              : Semantics(
                  button: true,
                  label: l10n.recipePhotoLabel(1),
                  child: GestureDetector(
                    onTap: () => context.push(Routes.recipePhotos(recipe.id)),
                    child: plate,
                  ),
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, plateTop + plateSize + 22, 24, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(recipe.title, style: AppText.title(42)),
              ),
              if (recipe.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: RecipeTextScale(
                    child: Text(
                      recipe.description,
                      style: AppText.body.copyWith(fontSize: 18),
                    ),
                  ),
                ),
              if (facts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(facts.join(' · '), style: AppText.label),
                ),
              PendingPill(pending: recipe.hasPendingWrites),
              if (failed)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Notice(message: l10n.errorSaveFailed),
                ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          top: safeTop + 9,
          child: Row(
            spacing: 10,
            children: [
              _HeaderButton(AppIcons.back, l10n.back, onBack),
              const Spacer(),
              RoundIconButton(
                icon: AppIcons.heart,
                label: recipe.isFavorite
                    ? l10n.recipeRemoveFavorite
                    : l10n.recipeAddFavorite,
                background: AppPalette.white,
                color: recipe.isFavorite
                    ? AppPalette.tomato.background
                    : AppPalette.ink,
                filledIcon: recipe.isFavorite,
                onPressed: () => ref
                    .read(recipeActionsProvider.notifier)
                    .setFavorite(recipe.id, isFavorite: !recipe.isFavorite),
              ),
              _HeaderButton(AppIcons.more, l10n.recipeMenu, onMenu),
            ],
          ),
        ),
      ],
    );
  }
}

/// Weiß in Hell und Dunkel, weil der Knopf auf dem Foto liegt.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton(this.icon, this.label, this.onPressed);

  final AppIcons icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: icon,
    label: label,
    onPressed: onPressed,
    background: AppPalette.white,
    color: AppPalette.ink,
  );
}
