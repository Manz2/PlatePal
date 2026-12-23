import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/settings/device_settings.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/recipe.dart';
import '../domain/recipe_search.dart';
import 'recipe_actions.dart';
import 'recipe_providers.dart';

part 'recipe_list_providers.g.dart';

/// Suche und Filter der Liste. Ein anderes Konto erbt beides nicht.
@Riverpod(keepAlive: true)
class RecipeListFilter extends _$RecipeListFilter {
  @override
  RecipeFilter build() {
    ref.watch(currentUidProvider);
    return const RecipeFilter();
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  void setDiets(Set<Diet> diets) => state = state.copyWith(diets: diets);
}

/// Alle Rezepte sortiert und mit Suchtext. Ein gerade gelöschtes steht noch an
/// seiner alten Stelle, solange „Rückgängig“ gilt.
@riverpod
AsyncValue<List<SearchableRecipe>> recipeSearchIndex(Ref ref) {
  final deleted = ref.watch(
    recipeActionsProvider.select((state) => state.deleted),
  );
  final compare = switch (ref.watch(
    deviceSettingsProvider.select((settings) => settings.recipeSort),
  )) {
    RecipeSort.newest => compareByNewest,
    RecipeSort.title => compareByTitle,
  };
  return ref
      .watch(recipesProvider)
      .whenData(
        (all) => [
          for (final recipe in all) SearchableRecipe(recipe),
          // Hat der Server das Löschen abgelehnt, ist das Rezept wieder da.
          if (deleted != null && !all.any((it) => it.id == deleted.id))
            SearchableRecipe(deleted, isDeleted: true),
        ]..sort(compare),
      );
}

/// Was die Liste gerade zeigt.
@riverpod
AsyncValue<List<SearchableRecipe>> recipeList(Ref ref) {
  final filter = ref.watch(recipeListFilterProvider);
  return ref
      .watch(recipeSearchIndexProvider)
      .whenData((index) => searchRecipes(index, filter));
}

/// Ob die Suche ohne den Filter nach Ernährung etwas fände.
@riverpod
bool recipeListHiddenByFilter(Ref ref) {
  final filter = ref.watch(recipeListFilterProvider);
  if (filter.diets.isEmpty) return false;
  final index = ref.watch(recipeSearchIndexProvider).value ?? const [];
  return searchRecipes(
    index,
    filter.copyWith(diets: const {}),
  ).any((item) => !item.isDeleted);
}

/// Farbplatz jedes Rezepts in der ungefilterten Liste, für Screens außerhalb
/// der Liste.
@riverpod
Map<String, int> recipeColorSlots(Ref ref) {
  final items = ref.watch(recipeSearchIndexProvider).value ?? const [];
  return {
    for (final (index, item) in items.indexed)
      item.recipe.id: colorSlotAt(index, items.length),
  };
}

/// Farbplatz an einer Stelle der sichtbaren Liste, damit sich die Farben bei
/// jeder Sortierung und Suche regelmäßig abwechseln. Gezählt wird von unten:
/// Kommt oben ein neues Rezept dazu, behalten die anderen ihre Farbe.
int colorSlotAt(int index, int length) => length - 1 - index;
