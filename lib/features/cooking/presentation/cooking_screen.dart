import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/device/screen_wakelock.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/async_page.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/message_page.dart';
import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';
import 'widgets/cooking_view.dart';

/// Kochmodus: ein Schritt je Seite, der Bildschirm bleibt an.
class CookingScreen extends ConsumerWidget {
  const CookingScreen({required this.recipeId, this.servings, super.key});

  final String recipeId;

  /// Auf der Detailseite gewählte Portionen.
  final int? servings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(keepScreenOnProvider);
    final l10n = AppLocalizations.of(context);
    final tone = AppPalette.of(context).mustardPage;
    void leave() =>
        context.canPop() ? context.pop() : context.go(Routes.recipe(recipeId));
    return AsyncPage(
      value: ref.watch(recipeProvider(recipeId)),
      tone: tone,
      notFoundMessage: l10n.recipeNotFound,
      notFoundAction: l10n.recipeToList,
      onNotFoundAction: () => context.go(Routes.recipes),
      onBack: leave,
      onRetry: () => ref.invalidate(recipesProvider),
      actionStyle: PillStyle.primary,
      builder: (recipe) => recipe.steps.isEmpty
          ? MessagePage(
              tone: tone,
              icon: AppIcons.plate,
              message: l10n.cookNoSteps,
              backIcon: AppIcons.close,
              backLabel: l10n.cookClose,
              onBack: leave,
              actionLabel: l10n.recipeEdit,
              onAction: () => context.push(Routes.editRecipe(recipeId)),
              actionStyle: PillStyle.primary,
            )
          : CookingView(
              recipe: recipe,
              servings: _servingsFor(recipe),
              onLeave: leave,
            ),
    );
  }

  /// Der Wert kommt aus der Adresse und kann alles sein.
  int? _servingsFor(Recipe recipe) => recipe.servings == null
      ? null
      : (servings ?? recipe.servings!).clamp(1, Recipe.maxServings);
}
