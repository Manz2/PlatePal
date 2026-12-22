import 'recipe.dart';

/// Rezepte eines Kontos.
///
/// Schreibende Methoden wirken sofort auf die Streams, auch ohne Netz. Ihr
/// Future endet erst, wenn der Server bestätigt hat; die UI wartet nicht darauf.
abstract interface class RecipesRepository {
  /// Alle Rezepte, neueste zuerst.
  Stream<List<Recipe>> watchAll();

  /// Neue ID, ohne Netz vergeben.
  String newId();

  /// Legt [recipe] an; auch zum Wiederherstellen nach dem Löschen.
  Future<void> create(Recipe recipe);

  /// Schreibt nur die Felder, in denen sich [after] von [before] unterscheidet.
  Future<void> update({required Recipe before, required Recipe after});

  Future<void> setFavorite(String id, {required bool isFavorite});

  Future<void> delete(String id);
}
