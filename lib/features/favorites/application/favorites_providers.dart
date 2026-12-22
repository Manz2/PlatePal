import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';

part 'favorites_providers.g.dart';

/// Rezepte mit Herz, neueste zuerst.
@riverpod
AsyncValue<List<Recipe>> favoriteRecipes(Ref ref) => ref
    .watch(recipesProvider)
    .whenData((all) => all.where((recipe) => recipe.isFavorite).toList());
