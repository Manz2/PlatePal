import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/images/stored_image.dart';

part 'recipe.freezed.dart';

/// Ernährungsweisen, nach denen sich filtern lässt. Die Namen stehen so in
/// Firestore.
enum Diet { vegan, vegetarian, glutenFree }

/// Eine Zutat. [rawAmount] ist der Originaltext der Menge; [quantity] und
/// [unit] sind gesetzt, wenn sich daraus rechnen lässt.
@freezed
abstract class Ingredient with _$Ingredient {
  const factory Ingredient({
    required String name,
    @Default('') String rawAmount,
    double? quantity,
    String? unit,
  }) = _Ingredient;
}

/// Ein Rezept des Kontos (docs/architecture/03-data-model.md).
@freezed
abstract class Recipe with _$Recipe {
  const factory Recipe({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default('') String description,
    int? servings,
    int? totalMinutes,
    @Default(<Ingredient>[]) List<Ingredient> ingredients,
    @Default(<String>[]) List<String> steps,
    @Default(<Diet>{}) Set<Diet> diets,
    StoredImage? cover,
    @Default(<StoredImage>[]) List<StoredImage> attachments,
    @Default(false) bool isFavorite,
    String? sourceUrl,

    /// Änderungen, die der Server noch nicht bestätigt hat.
    @Default(false) bool hasPendingWrites,
  }) = _Recipe;

  static const maxTitleLength = 200;
  static const maxDescriptionLength = 2000;
  static const maxIngredients = 200;
  static const maxSteps = 200;
  static const maxAttachments = 8;
  static const maxServings = 99;
}
