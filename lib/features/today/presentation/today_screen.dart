import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/page_states.dart';
import '../../recipes/application/recipe_list_providers.dart';
import '../../recipes/application/recipe_providers.dart';
import '../application/today_providers.dart';
import 'today_suggestion_view.dart';

/// Tab „Heute“: ein Vorschlag aus den eigenen Rezepten.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(todayRecipeProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSwitch = ref.watch(
      recipesProvider.select((recipes) => (recipes.value?.length ?? 0) > 1),
    );
    return switch (ref.watch(todayRecipeProvider)) {
      AsyncValue(value: null, hasValue: true) => const _NoRecipes(),
      AsyncValue(value: final recipe, hasValue: true) => TodaySuggestionView(
        recipe: recipe!,
        tone: AppPalette.of(context)
            .band(ref.watch(recipeColorSlotsProvider)[recipe.id] ?? 0),
        onNext: canSwitch ? ref.read(todayRecipeProvider.notifier).next : null,
      ),
      AsyncValue(:final error?) => LoadFailedPage(
        error: error,
        onRetry: () => ref.invalidate(recipesProvider),
      ),
      _ => ColorPage(
        tone: AppPalette.spinach,
        child: SafeArea(
          child: Stack(
            children: [PageTitle(l10n.todayTitle), const LoadingPlate()],
          ),
        ),
      ),
    };
  }
}

class _NoRecipes extends StatelessWidget {
  const _NoRecipes();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlatePage(
      tone: AppPalette.spinach,
      title: l10n.todayTitle,
      plate: Text(l10n.todayEmptyPlate),
      maxPlateSize: 330,
      message: l10n.todayEmptyMessage,
      actions: [
        PillButton(
          label: l10n.todayEmptyPhoto,
          icon: AppIcons.camera,
          style: PillStyle.mustard,
          onPressed: () => context.push(Routes.importPhoto),
        ),
        PillButton(
          label: l10n.newGallery,
          style: PillStyle.outline,
          onPressed: () => context.push(Routes.importPhotoFromGallery),
        ),
        PillButton(
          label: l10n.todayEmptyLink,
          style: PillStyle.outline,
          onPressed: () => context.push(Routes.importLink),
        ),
      ],
    );
  }
}
