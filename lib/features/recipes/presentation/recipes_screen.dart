import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/notice.dart';
import '../../../shared/widgets/page_states.dart';
import '../application/recipe_actions.dart';
import '../application/recipe_list_pending.dart';
import '../application/recipe_list_providers.dart';
import '../application/recipe_providers.dart';
import '../domain/recipe_search.dart';
import 'list/deleted_band.dart';
import 'list/pending_changes.dart';
import 'list/recipe_band.dart';
import 'list/recipe_list_empty.dart';
import 'list/recipe_list_header.dart';

/// Tab „Rezepte“: alle Rezepte als farbige Bänder mit Suche und Filter.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  final _scroll = ScrollController();
  final _headerKey = GlobalKey();
  late final _search = TextEditingController(
    text: ref.read(recipeListFilterProvider).query,
  );

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      recipeActionsProvider.select((state) => state.deleted?.id),
      (_, deletedId) {
        if (deletedId != null) _reveal(deletedId);
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Rollt zum Angebot „Rückgängig“, wenn es außerhalb des Bildes liegt, etwa
  /// weil das Rezept von „Heute“ aus geöffnet war.
  void _reveal(String id) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    final items = ref.read(recipeListProvider).value ?? const [];
    final index = items.indexWhere((item) => item.recipe.id == id);
    final header = _headerKey.currentContext?.size?.height;
    if (index < 0 || header == null) return;
    final height = RecipeBand.heightOf(context);
    final top = header + index * height;
    final position = _scroll.position;
    final visibleEnd =
        position.pixels +
        position.viewportDimension -
        ScrollableFill.navBarInset -
        MediaQuery.paddingOf(context).bottom;
    if (top >= position.pixels && top + height <= visibleEnd) return;
    _scroll.jumpTo(
      (top - height).clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  });

  void _clearSearch() {
    _search.clear();
    ref.read(recipeListFilterProvider.notifier).setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    // Suche und Filter ändern die Liste; ein anderes Konto leert das Feld.
    ref.listen(recipeListFilterProvider.select((filter) => filter.query), (
      _,
      query,
    ) {
      if (query != _search.text) _search.text = query;
    });
    final list = ref.watch(recipeListProvider);
    if (list case AsyncValue(value: null, :final error?)) {
      return LoadFailedPage(
        error: error,
        onRetry: () => ref.invalidate(recipesProvider),
      );
    }
    final items = list.value;
    return ColorPage(
      tone: AppPalette.of(context).page,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: _Top(key: _headerKey, search: _search),
            ),
            if (items == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: ScrollableFill.navBarInset),
                  child: LoadingPlate(),
                ),
              )
            else ...[
              _Bands(items: items),
              if (items.every((item) => item.isDeleted))
                SliverToBoxAdapter(
                  child: _EmptyState(
                    hasOffer: items.isNotEmpty,
                    onClearSearch: _clearSearch,
                  ),
                ),
            ],
            SliverToBoxAdapter(
              child: SizedBox(
                height:
                    ScrollableFill.navBarInset +
                    MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Titel, Suche und Hinweise über den Bändern.
class _Top extends ConsumerWidget {
  const _Top({required this.search, super.key});

  final TextEditingController search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasRecipes = ref.watch(
      recipeSearchIndexProvider.select((index) => index.value?.isNotEmpty),
    );
    final failed = ref.watch(
      recipeActionsProvider.select((state) => state.failure != null),
    );
    final pending = ref.watch(pendingNoticeProvider)
        ? ref.watch(pendingRecipesProvider).length
        : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageTitle(l10n.recipesTitle),
        if (hasRecipes ?? true) ...[
          const SizedBox(height: 16),
          RecipeListHeader(controller: search),
        ],
        if (failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
            child: Row(
              spacing: 4,
              children: [
                Expanded(child: Notice(message: l10n.errorSaveFailed)),
                RoundIconButton(
                  icon: AppIcons.close,
                  label: l10n.close,
                  background: Colors.transparent,
                  color: AppPalette.of(context).page.foreground,
                  onPressed: ref
                      .read(recipeActionsProvider.notifier)
                      .clearFailure,
                ),
              ],
            ),
          ),
        if (pending > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: PendingPill(count: pending),
          ),
        SizedBox(height: failed || pending > 0 ? 16 : 20),
      ],
    );
  }
}

class _Bands extends ConsumerWidget {
  const _Bands({required this.items});

  final List<SearchableRecipe> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final slots = ref.watch(recipeColorSlotsProvider);
    final pending = ref.watch(pendingNoticeProvider)
        ? {
            for (final pending in ref.watch(pendingRecipesProvider))
              pending.recipe.id,
          }
        : const <String>{};
    return SliverFixedExtentList(
      itemExtent: RecipeBand.heightOf(context),
      delegate: SliverChildBuilderDelegate(
        childCount: items.length,
        // Hält die Frist des Angebots am Leben, wenn sich Plätze verschieben.
        findChildIndexCallback: (key) {
          final index = items.indexWhere((item) => _keyOf(item) == key);
          return index < 0 ? null : index;
        },
        (context, index) {
          final item = items[index];
          final recipe = item.recipe;
          return item.isDeleted
              ? DeletedBand(key: _keyOf(item), recipe: recipe)
              : RecipeBand(
                  key: _keyOf(item),
                  recipe: recipe,
                  tone: palette.band(slots[recipe.id] ?? 0),
                  isPending: pending.contains(recipe.id),
                );
        },
      ),
    );
  }

  static ValueKey<(String, bool)> _keyOf(SearchableRecipe item) =>
      ValueKey((item.recipe.id, item.isDeleted));
}

/// Unter den Bändern, wenn kein Rezept zu sehen ist.
class _EmptyState extends ConsumerWidget {
  const _EmptyState({required this.hasOffer, required this.onClearSearch});

  /// Darüber steht noch „Rückgängig“.
  final bool hasOffer;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasRecipes = ref.watch(
      recipesProvider.select((recipes) => recipes.value?.isNotEmpty ?? false),
    );
    if (hasRecipes) return NoMatches(onClearSearch: onClearSearch);
    return hasOffer ? const SizedBox.shrink() : const NoRecipes();
  }
}
