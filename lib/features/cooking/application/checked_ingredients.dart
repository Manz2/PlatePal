import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_providers.dart';
import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';

part 'checked_ingredients.g.dart';

/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.
@Riverpod(keepAlive: true)
class CheckedIngredients extends _$CheckedIngredients {
  @override
  Set<int> build(String recipeId) {
    ref.watch(currentUidProvider);
    List<Ingredient>? known;
    ref.listen(recipesProvider, (_, next) {
      final current = next.value
          ?.where((recipe) => recipe.id == recipeId)
          .firstOrNull
          ?.ingredients;
      if (current == null) return;
      // Nach dem Bearbeiten stehen die Haken sonst an der falschen Zutat.
      if (known != null && !listEquals(known, current)) state = const {};
      known = current;
    }, fireImmediately: true);
    return const {};
  }

  void toggle(int index) => state = state.contains(index)
      ? state.difference({index})
      : {...state, index};
}
