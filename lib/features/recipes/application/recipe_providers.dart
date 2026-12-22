import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/firestore_recipes_repository.dart';
import '../domain/recipe.dart';
import '../domain/recipes_repository.dart';

part 'recipe_providers.g.dart';

/// `null` ohne angemeldetes Konto.
@Riverpod(keepAlive: true)
RecipesRepository? recipesRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return FirestoreRecipesRepository(
    ref.watch(firestoreProvider),
    uid,
    logger: ref.watch(appLoggerProvider),
  );
}

/// Alle Rezepte des Kontos, neueste zuerst.
///
/// Nicht `keepAlive`: Beim Neuladen behält Riverpod den letzten Stand, und ein
/// anderes Konto sähe kurz fremde Rezepte. Die Tabs halten den Stream am Leben,
/// bis die Sitzung endet.
@riverpod
Stream<List<Recipe>> recipes(Ref ref) {
  if (ref.watch(currentUidProvider) == null) return Stream.value(const []);
  return ref.watch(recipesRepositoryProvider)!.watchAll();
}

/// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.
@riverpod
AsyncValue<Recipe?> recipe(Ref ref, String id) => ref
    .watch(recipesProvider)
    .whenData((all) => all.where((recipe) => recipe.id == id).firstOrNull);

/// Farbplatz jedes Rezepts. Ältere Rezepte behalten ihren Platz, wenn neue
/// dazukommen, und Nachbarn in der Liste haben verschiedene Farben.
@riverpod
Map<String, int> recipeColorSlots(Ref ref) {
  final all = [...?ref.watch(recipesProvider).value]
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  return {for (final (index, recipe) in all.indexed) recipe.id: index};
}
