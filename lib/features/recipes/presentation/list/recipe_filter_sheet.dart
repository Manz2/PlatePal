import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/device_settings.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../application/recipe_list_providers.dart';
import '../../domain/recipe.dart';

Future<void> showRecipeFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppPalette.ink.withValues(alpha: 0.55),
      // Das Blatt ist auch im dunklen Design gelb und braucht dort die
      // schwarzen Knöpfe der hellen Palette.
      builder: (context) => Theme(
        data: Theme.of(context).copyWith(extensions: const [AppPalette.light]),
        child: const AppSheet(
          tone: AppPalette.mustard,
          child: RecipeFilterSheet(),
        ),
      ),
    );

/// Filter und Sortierung. Gilt erst mit „Rezepte zeigen“.
class RecipeFilterSheet extends ConsumerStatefulWidget {
  const RecipeFilterSheet({super.key});

  @override
  ConsumerState<RecipeFilterSheet> createState() => _RecipeFilterSheetState();
}

class _RecipeFilterSheetState extends ConsumerState<RecipeFilterSheet> {
  late final _diets = {...ref.read(recipeListFilterProvider).diets};
  late var _sort = ref.read(deviceSettingsProvider).recipeSort;

  void _toggle(Diet diet) => setState(() {
    if (!_diets.remove(diet)) _diets.add(diet);
  });

  void _apply() {
    ref.read(recipeListFilterProvider.notifier).setDiets({..._diets});
    unawaited(ref.read(deviceSettingsProvider.notifier).setRecipeSort(_sort));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget sortPill(RecipeSort sort, String label) => Expanded(
      child: ChoicePill(
        label: label,
        height: 54,
        selected: _sort == sort,
        selectedTone: AppPalette.of(context).primaryAction,
        onPressed: () => setState(() => _sort = sort),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(l10n.recipesFilterTitle, style: AppText.title(34)),
              ),
            ),
            RoundIconButton(
              icon: AppIcons.close,
              label: l10n.recipesFilterClose,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final (diet, icon, label) in [
              (Diet.vegan, AppIcons.leaf, l10n.dietVegan),
              (Diet.vegetarian, AppIcons.carrot, l10n.dietVegetarian),
              (Diet.glutenFree, AppIcons.glutenFree, l10n.dietGlutenFree),
            ])
              Expanded(
                child: _DietChoice(
                  icon: icon,
                  label: label,
                  selected: _diets.contains(diet),
                  onPressed: () => _toggle(diet),
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.recipesSort,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                sortPill(RecipeSort.newest, l10n.recipesSortNewest),
                sortPill(RecipeSort.title, l10n.recipesSortTitle),
              ],
            ),
          ],
        ),
        PillButton(
          label: l10n.recipesFilterApply,
          height: 58,
          onPressed: _apply,
        ),
      ],
    );
  }
}

/// Runder Auswahlknopf mit Namen darunter.
class _DietChoice extends StatelessWidget {
  const _DietChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final AppIcons icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = AppPalette.of(context).accent;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Column(
          spacing: 10,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 104),
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? accent.background : AppPalette.white,
                  ),
                  child: selected
                      ? AppIcon(
                          AppIcons.check,
                          size: 48,
                          strokeWidth: 2.5,
                          color: accent.foreground,
                        )
                      : AppIcon(
                          icon,
                          size: 46,
                          strokeWidth: 1.7,
                          color: accent.background,
                        ),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: AppText.label),
            ),
          ],
        ),
      ),
    );
  }
}
