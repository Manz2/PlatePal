import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/images/image_picking.dart';
import '../../../core/images/image_store.dart';
import '../../../core/images/stored_image.dart';
import '../../../core/time/clock_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../recipe_import/application/recipe_import_providers.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import 'recipe_actions.dart';
import 'recipe_providers.dart';

part 'recipe_editor.freezed.dart';
part 'recipe_editor.g.dart';

/// Wohin ein Bild im Editor gehört.
enum PhotoSlot { cover, attachments }

@freezed
abstract class RecipeEditorState with _$RecipeEditorState {
  const factory RecipeEditorState({
    /// ID des Rezepts; bei einem neuen schon beim Öffnen vergeben.
    required String id,
    required RecipeDraft draft,

    /// Stand beim Öffnen. Nur Abweichungen davon werden gespeichert.
    required RecipeDraft initial,

    /// Rezept beim Öffnen, `null` bei einem neuen.
    Recipe? before,

    /// Der Entwurf stammt aus dem KI-Import und will geprüft werden.
    @Default(false) bool isReview,

    /// Nach dem ersten Versuch zu speichern stehen Fehler an den Feldern.
    @Default(false) bool showIssues,

    /// Hier wird gerade ein Bild übernommen.
    PhotoSlot? addingTo,

    /// Hier ging das letzte Bild schief, und warum.
    ({PhotoSlot slot, Failure failure})? photoError,
  }) = _RecipeEditorState;

  const RecipeEditorState._();

  Set<DraftIssue> get issues =>
      showIssues ? draft.issues(initial: initial) : const {};

  bool get hasChanges => draft.differsFrom(initial);
}

/// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
///
/// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
/// währenddessen, bleibt er stehen.
@riverpod
class RecipeEditor extends _$RecipeEditor {
  /// Hier hinzugefügte Bilder; stehen sie am Ende in keinem Rezept, werden sie
  /// verworfen.
  final _added = <StoredImage>[];
  Recipe? _saved;

  @override
  Future<RecipeEditorState?> build({
    String? recipeId,
    String? initialTitle,
  }) async {
    // Ohne Anmeldung ist die Liste nur leer, nicht das Rezept weg: warten.
    if (ref.watch(currentUidProvider) == null) {
      return Completer<RecipeEditorState?>().future;
    }
    final store = ref.read(imageStoreProvider);
    ref.onDispose(() {
      final used = {_saved?.cover, ...?_saved?.attachments};
      for (final image in _added) {
        if (!used.contains(image)) unawaited(store.discard(image));
      }
    });
    if (recipeId == null) return _newRecipe(initialTitle ?? '');

    final all = await _firstRecipes();
    final recipe = all.where((recipe) => recipe.id == recipeId).firstOrNull;
    if (recipe == null) return null;
    final draft = RecipeDraft.fromRecipe(recipe);
    return RecipeEditorState(
      id: recipe.id,
      draft: draft,
      initial: draft,
      before: recipe,
    );
  }

  /// Der erste bekannte Stand; spätere ändern den Entwurf nicht mehr.
  Future<List<Recipe>> _firstRecipes() {
    final first = Completer<List<Recipe>>();
    ref.listen(recipesProvider, fireImmediately: true, (_, next) {
      // Beim Neuladen steht noch der alte Stand oder Fehler da.
      if (first.isCompleted || next.isLoading) return;
      if (next.value case final recipes?) {
        first.complete(recipes);
      } else if (next case AsyncError(:final error, :final stackTrace)) {
        first.completeError(error, stackTrace);
      }
    });
    return first.future;
  }

  RecipeEditorState? _newRecipe(String title) {
    final id = ref.read(recipesRepositoryProvider)?.newId();
    if (id == null) return null;
    final imported = ref.read(importResultProvider);
    final blank = RecipeDraft.blank(title: title);
    return RecipeEditorState(
      id: id,
      draft: imported == null ? blank : RecipeDraft.fromImport(imported),
      initial: blank,
      isReview: imported != null,
    );
  }

  void edit(RecipeDraft Function(RecipeDraft draft) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(draft: change(current.draft)));
  }

  void editIngredient(int key, {String? name, String? amount}) => edit(
    (draft) => draft.copyWith(
      ingredients: [
        for (final row in draft.ingredients)
          row.key == key
              ? row.copyWith(
                  name: name ?? row.name,
                  amount: amount ?? row.amount,
                  uncertain: false,
                )
              : row,
      ],
    ),
  );

  void removeIngredient(int key) => edit(
    (draft) => draft.copyWith(
      ingredients: [
        for (final row in draft.ingredients)
          if (row.key != key) row,
      ],
    ),
  );

  void moveIngredient(int from, int to) => edit(
    (draft) => draft.copyWith(ingredients: _moved(draft.ingredients, from, to)),
  );

  void editStep(int key, String text) => edit(
    (draft) => draft.copyWith(
      steps: [
        for (final row in draft.steps)
          row.key == key ? row.copyWith(text: text, uncertain: false) : row,
      ],
    ),
  );

  void removeStep(int key) => edit(
    (draft) => draft.copyWith(
      steps: [
        for (final row in draft.steps)
          if (row.key != key) row,
      ],
    ),
  );

  void moveStep(int from, int to) =>
      edit((draft) => draft.copyWith(steps: _moved(draft.steps, from, to)));

  /// Portionen; unter 1 steht „Keine Angabe“.
  void changeServings(int by) => edit((draft) {
    final next = (draft.servings ?? 0) + by;
    return draft.copyWith(
      servings: next < 1 ? null : next.clamp(1, Recipe.maxServings),
    );
  });

  void toggleDiet(Diet diet) => edit(
    (draft) => draft.copyWith(
      diets: draft.diets.contains(diet)
          ? draft.diets.difference({diet})
          : {...draft.diets, diet},
    ),
  );

  void removeCover() => edit((draft) => draft.copyWith(cover: null));

  void removeAttachment(StoredImage image) => edit(
    (draft) => draft.copyWith(
      attachments: [
        for (final other in draft.attachments)
          if (other != image) other,
      ],
    ),
  );

  Future<void> takePhoto(PhotoSlot slot) =>
      _addPhotos(slot, (picking) async => [?await picking.takePhoto()]);

  Future<void> pickPhotos(PhotoSlot slot) => _addPhotos(
    slot,
    (picking) async => switch (slot) {
      PhotoSlot.cover => [?await picking.pickImage()],
      PhotoSlot.attachments => await picking.pickImages(limit: _freeSlots),
    },
  );

  int get _freeSlots =>
      Recipe.maxAttachments - (state.value?.draft.attachments.length ?? 0);

  Future<void> _addPhotos(
    PhotoSlot slot,
    Future<List<String>> Function(ImagePicking picking) pick,
  ) async {
    final current = state.value;
    if (current == null || current.addingTo != null) return;
    if (slot == PhotoSlot.attachments && _freeSlots == 0) return;
    final store = ref.read(imageStoreProvider);
    final logger = ref.read(appLoggerProvider);
    state = AsyncData(current.copyWith(addingTo: slot, photoError: null));
    ({PhotoSlot slot, Failure failure})? error;
    try {
      for (final path in await pick(ref.read(imagePickingProvider))) {
        final image = await store.add(
          localPath: path,
          folder: 'recipes/${current.id}',
        );
        if (!ref.mounted) {
          await store.discard(image);
          return;
        }
        _added.add(image);
        edit(
          (draft) => switch (slot) {
            PhotoSlot.cover => draft.copyWith(cover: image),
            PhotoSlot.attachments => draft.copyWith(
              attachments: [...draft.attachments, image],
            ),
          },
        );
      }
    } on Failure catch (failure, stackTrace) {
      if (failure is UnexpectedFailure) {
        logger.error('Bild nicht übernommen', failure, stackTrace);
      }
      error = (slot: slot, failure: failure);
    }
    if (!ref.mounted) return;
    state = AsyncData(
      state.requireValue!.copyWith(addingTo: null, photoError: error),
    );
  }

  /// Speichert sofort, auch ohne Netz. `false`, wenn noch Angaben fehlen.
  bool save() {
    final current = state.value;
    if (current == null || current.addingTo != null) return false;
    if (current.draft.issues(initial: current.initial).isNotEmpty) {
      state = AsyncData(current.copyWith(showIssues: true));
      return false;
    }
    final now = ref.read(clockProvider).now();
    final actions = ref.read(recipeActionsProvider.notifier);
    if (current.before case final before?) {
      final after = current.draft.applyTo(before, initial: current.initial);
      _saved = after;
      if (after != before) {
        actions.update(
          before: before,
          after: after.copyWith(updatedAt: now),
        );
      }
    } else {
      final recipe = current.draft.toRecipe(id: current.id, now: now);
      _saved = recipe;
      actions.create(recipe);
    }
    return true;
  }

  void delete() {
    final before = state.value?.before;
    if (before == null) return;
    // Stand von jetzt, damit „Rückgängig“ nichts Altes zurückholt.
    final current = ref.read(recipeProvider(before.id)).value ?? before;
    ref.read(recipeActionsProvider.notifier).delete(current);
  }

  static List<T> _moved<T>(List<T> rows, int from, int to) {
    final next = [...rows];
    next.insert(to, next.removeAt(from));
    return next;
  }
}
