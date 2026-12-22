import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/plate.dart';
import '../../application/recipe_list_providers.dart';

/// Noch gar keine Rezepte.
class NoRecipes extends StatelessWidget {
  const NoRecipes({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EmptyBody(
      plate: const AppIcon(AppIcons.book, size: 72, strokeWidth: 1.5),
      message: l10n.recipesEmpty,
      actions: [
        PillButton(
          label: l10n.recipesEmptyAction,
          onPressed: () => context.go(Routes.newRecipe),
        ),
      ],
    );
  }
}

/// Suche oder Filter finden nichts.
class NoMatches extends ConsumerWidget {
  const NoMatches({required this.onClearSearch, super.key});

  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(recipeListFilterProvider).query.trim();
    // Nur der Filter ist schuld: „hast du noch nicht“ wäre falsch.
    final onlyFilter =
        query.isEmpty || ref.watch(recipeListHiddenByFilterProvider);
    return _EmptyBody(
      plate: Text(
        l10n.recipesNothingFound,
        style: const TextStyle(fontSize: 20),
      ),
      message: onlyFilter
          ? l10n.recipesNoFilterMatch
          : l10n.recipesNoMatch(query),
      actions: [
        if (onlyFilter)
          PillButton(
            label: l10n.recipesClearFilter,
            onPressed: () =>
                ref.read(recipeListFilterProvider.notifier).setDiets(const {}),
          )
        else
          PillButton(
            label: l10n.recipesCreateQuery(query),
            onPressed: () => context.push(Routes.createRecipeNamed(query)),
          ),
        if (query.isNotEmpty)
          PillButton(
            label: l10n.recipesClearSearch,
            style: PillStyle.outline,
            onPressed: onClearSearch,
          ),
      ],
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.plate,
    required this.message,
    required this.actions,
  });

  final Widget plate;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Center(
          child: EmptyPlate(
            size: (MediaQuery.sizeOf(context).height - 480).clamp(170, 230),
            color: AppPalette.mustard.background,
            ringColor: AppPalette.ink,
            child: plate,
          ),
        ),
        const SizedBox(height: 6),
        Text(message, style: AppText.body),
        ...actions,
      ],
    ),
  );
}
