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
import '../../../shared/widgets/plate.dart';
import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';
import '../application/favorites_providers.dart';

/// Tab „Favoriten“: alle Rezepte mit Herz als Teller.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tone = AppPalette.of(context).rosePage;
    return switch (ref.watch(favoriteRecipesProvider)) {
      AsyncValue(value: final recipes?) when recipes.isEmpty => PlatePage(
        tone: tone,
        title: l10n.favoritesTitle,
        plate: const AppIcon(AppIcons.heart, size: 84, strokeWidth: 1.5),
        maxPlateSize: 310,
        message: l10n.favoritesEmpty,
        actions: [
          PillButton(
            label: l10n.favoritesEmptyAction,
            onPressed: () => context.go(Routes.recipes),
          ),
        ],
      ),
      AsyncValue(value: final recipes?) => ColorPage(
        tone: tone,
        child: _FavoritesGrid(recipes: recipes),
      ),
      AsyncValue(:final error?) => LoadFailedPage(
        error: error,
        onRetry: () => ref.invalidate(recipesProvider),
      ),
      _ => ColorPage(tone: tone, child: const LoadingPlate()),
    };
  }
}

class _FavoritesGrid extends StatelessWidget {
  const _FavoritesGrid({required this.recipes});

  static const _plateSize = 168.0;
  static const _gap = 12.0;
  static const _title = TextStyle(
    fontSize: 19,
    height: 1.1,
    fontWeight: FontWeight.w700,
  );

  final List<Recipe> recipes;

  @override
  Widget build(BuildContext context) {
    final titleHeight = MediaQuery.textScalerOf(context).scale(19) * 1.1 * 2;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageTitle(AppLocalizations.of(context).favoritesTitle),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              20,
              24,
              20,
              ScrollableFill.navBarInset + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                crossAxisSpacing: 14,
                mainAxisSpacing: 22,
                mainAxisExtent: _plateSize + _gap + titleHeight + 2,
              ),
              itemCount: recipes.length,
              itemBuilder: (context, index) =>
                  _FavoriteTile(recipe: recipes[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(Routes.recipe(recipe.id)),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) => RecipePlate(
              cover: recipe.cover,
              size: constraints.maxWidth.clamp(0, _FavoritesGrid._plateSize),
            ),
          ),
          const SizedBox(height: _FavoritesGrid._gap),
          Text(
            recipe.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: _FavoritesGrid._title,
          ),
        ],
      ),
    ),
  );
}
