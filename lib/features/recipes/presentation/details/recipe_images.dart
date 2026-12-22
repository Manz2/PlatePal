import '../../../../core/images/stored_image.dart';
import '../../domain/recipe.dart';

/// Alle Bilder eines Rezepts in der Reihenfolge des Foto-Betrachters:
/// Titelbild zuerst, dann die Anhänge.
List<StoredImage> recipeImages(Recipe recipe) => [
  ?recipe.cover,
  ...recipe.attachments,
];

/// Stelle des Anhangs [index] in [recipeImages].
int attachmentPosition(Recipe recipe, int index) =>
    recipe.cover == null ? index : index + 1;
