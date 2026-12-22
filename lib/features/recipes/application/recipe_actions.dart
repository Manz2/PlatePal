import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/recipe.dart';
import '../domain/recipes_repository.dart';
import 'recipe_providers.dart';

part 'recipe_actions.freezed.dart';
part 'recipe_actions.g.dart';

@freezed
abstract class RecipeActionsState with _$RecipeActionsState {
  const factory RecipeActionsState({
    /// Zuletzt gelöschtes Rezept, solange „Rückgängig“ möglich ist. Die Liste
    /// zeigt das Angebot an dessen alter Stelle.
    Recipe? deleted,

    /// Der Server hat die letzte Änderung abgelehnt.
    Failure? failure,
  }) = _RecipeActionsState;
}

/// Alle schreibenden Aktionen an Rezepten.
///
/// Sie wirken sofort auf `recipesProvider`, auch ohne Netz. Lehnt der Server
/// später ab, nimmt Firestore die Änderung zurück und [RecipeActionsState]
/// trägt den Fehler.
@Riverpod(keepAlive: true)
class RecipeActions extends _$RecipeActions {
  @override
  RecipeActionsState build() {
    // Ein anderes Konto erbt weder Angebot noch Fehler.
    ref.watch(currentUidProvider);
    return const RecipeActionsState();
  }

  void create(Recipe recipe) => _write((it) => it.create(recipe));

  void update({required Recipe before, required Recipe after}) =>
      _write((it) => it.update(before: before, after: after));

  void setFavorite(String id, {required bool isFavorite}) =>
      _write((it) => it.setFavorite(id, isFavorite: isFavorite));

  void delete(Recipe recipe) {
    state = state.copyWith(deleted: recipe);
    _write((it) => it.delete(recipe.id), deletedId: recipe.id);
  }

  void undoDelete() {
    final recipe = state.deleted;
    if (recipe == null) return;
    state = state.copyWith(deleted: null);
    _write((it) => it.create(recipe));
  }

  /// Das Angebot „Rückgängig“ ist abgelaufen.
  void dismissDeleted() => state = state.copyWith(deleted: null);

  void clearFailure() => state = state.copyWith(failure: null);

  void _write(
    Future<void> Function(RecipesRepository repository) write, {
    String? deletedId,
  }) {
    final repository = ref.read(recipesRepositoryProvider);
    if (repository == null) return;
    state = state.copyWith(failure: null);
    unawaited(_track(write(repository), deletedId: deletedId));
  }

  Future<void> _track(Future<void> confirmed, {String? deletedId}) async {
    // Nach einem Kontowechsel gilt `mounted` nur für diese `ref` nicht mehr.
    final ref = this.ref;
    final logger = ref.read(appLoggerProvider);
    try {
      await confirmed;
    } on Failure catch (failure, stackTrace) {
      logger.error('Rezept nicht gespeichert', failure, stackTrace);
      if (!ref.mounted) return;
      // Nach abgelehntem Löschen ist das Rezept wieder da.
      final restored = deletedId != null && state.deleted?.id == deletedId;
      state = state.copyWith(
        failure: failure,
        deleted: restored ? null : state.deleted,
      );
    }
  }
}
