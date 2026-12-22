import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_providers.dart';
import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';

part 'checked_ingredients.g.dart';

/// Haken je Rezept mit den Zutaten, zu denen sie gehören.
typedef _Checks = ({List<Ingredient> ingredients, Set<int> checked});

/// Alle Haken dieser Sitzung. Hört nicht auf die Rezepte, sonst hielte es deren
/// Stream über einen Kontowechsel hinweg fest.
@Riverpod(keepAlive: true)
class _SessionChecks extends _$SessionChecks {
  @override
  Map<String, _Checks> build() {
    ref.watch(currentUidProvider);
    return const {};
  }

  void put(String recipeId, _Checks checks) =>
      state = {...state, recipeId: checks};
}

/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.
@riverpod
class CheckedIngredients extends _$CheckedIngredients {
  @override
  Set<int> build(String recipeId) {
    final checks = ref.watch(
      _sessionChecksProvider.select((all) => all[recipeId]),
    );
    if (checks == null) return const {};
    // Nach dem Bearbeiten stehen die Haken sonst an der falschen Zutat.
    final isSame = ref.watch(
      recipeProvider(recipeId).select((recipe) {
        final current = recipe.value?.ingredients;
        return current == null || listEquals(current, checks.ingredients);
      }),
    );
    return isSame ? checks.checked : const {};
  }

  void toggle(int index) {
    final recipe = ref.read(recipeProvider(recipeId)).value;
    if (recipe == null) return;
    ref.read(_sessionChecksProvider.notifier).put(recipeId, (
      ingredients: recipe.ingredients,
      checked: state.contains(index)
          ? state.difference({index})
          : {...state, index},
    ));
  }
}
