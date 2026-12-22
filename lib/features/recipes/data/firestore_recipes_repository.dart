import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/firebase/confirmed_by_server.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/recipe.dart';
import '../domain/recipes_repository.dart';
import 'recipe_mapper.dart';

final class FirestoreRecipesRepository implements RecipesRepository {
  FirestoreRecipesRepository(
    FirebaseFirestore firestore,
    String uid, {
    required this._logger,
  }) : _recipes = firestore.collection(FirestorePaths.recipes(uid));

  final CollectionReference<Map<String, dynamic>> _recipes;
  final AppLogger _logger;

  /// Schon gemeldete defekte Dokumente.
  final _unreadable = <String>{};

  @override
  Stream<List<Recipe>> watchAll() => firestoreStream(
    () => confirmedByServer(
      _recipes
          // Erst mit den Metadaten verschwindet `hasPendingWrites` wieder.
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => (
              value: _readAll(snapshot),
              isEmpty: snapshot.docs.isEmpty,
              isFromCache: snapshot.metadata.isFromCache,
            ),
          ),
    ).distinct(listEquals),
  );

  @override
  String newId() => _recipes.doc().id;

  @override
  Future<void> create(Recipe recipe) =>
      firestoreCommand(() => _recipes.doc(recipe.id).set(writeRecipe(recipe)));

  @override
  Future<void> update({required Recipe before, required Recipe after}) async {
    final changes = writeRecipeChanges(before, after);
    if (changes.isEmpty) return;
    await _update(after.id, changes);
  }

  @override
  Future<void> setFavorite(String id, {required bool isFavorite}) =>
      _update(id, {'isFavorite': isFavorite});

  @override
  Future<void> delete(String id) =>
      firestoreCommand(() => _recipes.doc(id).delete());

  Future<void> _update(String id, Map<String, Object?> changes) =>
      firestoreCommand(
        () => _recipes.doc(id).update({
          ...changes,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  List<Recipe> _readAll(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final recipes = [for (final doc in snapshot.docs) ?_read(doc)]
      ..sort((a, b) {
        final byDate = b.createdAt.compareTo(a.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
    return List.unmodifiable(recipes);
  }

  /// Ein defektes Dokument darf nicht alle anderen Rezepte verbergen.
  Recipe? _read(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    try {
      return readRecipe(
        doc.id,
        doc.data(),
        hasPendingWrites: doc.metadata.hasPendingWrites,
      );
    } on Object catch (error, stack) {
      if (_unreadable.add(doc.id)) {
        _logger.error('Rezept nicht lesbar', error, stack);
      }
      return null;
    }
  }
}
