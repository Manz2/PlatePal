import 'package:freezed_annotation/freezed_annotation.dart';

import '../../recipes/domain/recipe.dart';

part 'imported_recipe.freezed.dart';

/// Woraus die KI ein Rezept liest.
@freezed
sealed class ImportSource with _$ImportSource {
  /// Bis zu [maxPhotos] Fotos als lokale Dateien.
  const factory ImportSource.photos(List<String> localPaths) = PhotoSource;

  const factory ImportSource.link(Uri url) = LinkSource;

  static const maxPhotos = 5;
}

@freezed
abstract class ImportedIngredient with _$ImportedIngredient {
  const factory ImportedIngredient({
    required Ingredient ingredient,

    /// Die KI konnte die Stelle nicht sicher lesen.
    @Default(false) bool uncertain,
  }) = _ImportedIngredient;
}

@freezed
abstract class ImportedStep with _$ImportedStep {
  const factory ImportedStep({
    required String text,
    @Default(false) bool uncertain,
  }) = _ImportedStep;
}

/// Ergebnis des KI-Imports; wird im Editor geprüft und erst dann gespeichert
/// (docs/architecture/11-ai-import.md).
@freezed
abstract class ImportedRecipe with _$ImportedRecipe {
  const factory ImportedRecipe({
    required String title,
    @Default('') String description,
    int? servings,
    int? totalMinutes,
    @Default(<ImportedIngredient>[]) List<ImportedIngredient> ingredients,
    @Default(<ImportedStep>[]) List<ImportedStep> steps,
    @Default(<Diet>{}) Set<Diet> diets,
    String? sourceUrl,
  }) = _ImportedRecipe;
}
