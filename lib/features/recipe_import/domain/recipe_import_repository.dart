import 'imported_recipe.dart';

abstract interface class RecipeImportRepository {
  /// Liest ein Rezept aus [source]. Braucht Netz.
  Future<ImportedRecipe> import(ImportSource source);
}
