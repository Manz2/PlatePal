import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/imported_recipe.dart';
import '../domain/recipe_import_repository.dart';

part 'recipe_import_providers.g.dart';

/// `null` ohne angemeldetes Konto.
@Riverpod(keepAlive: true)
RecipeImportRepository? recipeImportRepository(Ref ref) =>
    throw UnimplementedError('recipeImportRepositoryProvider fehlt noch');

/// Ergebnis des letzten Imports, das der Editor übernimmt.
@Riverpod(keepAlive: true)
class ImportResult extends _$ImportResult {
  @override
  ImportedRecipe? build() => null;

  void set(ImportedRecipe result) => state = result;

  void clear() => state = null;
}
