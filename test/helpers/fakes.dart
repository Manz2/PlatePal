import 'dart:async';
import 'dart:io';

import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/images/stored_image.dart';
import 'package:platepal/features/auth/domain/auth_repository.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipe_import/domain/recipe_import_repository.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/domain/recipes_repository.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

/// Wert mit Stream, der neuen Zuhörern sofort den aktuellen Stand gibt.
class ValueStream<T> {
  ValueStream(this._value);

  T _value;
  final _controller = StreamController<T>.broadcast(sync: true);

  T get value => _value;

  set value(T next) {
    _value = next;
    _controller.add(next);
  }

  void addError(Object error) => _controller.addError(error);

  Stream<T> get stream => Stream.multi((listener) {
    listener.add(_value);
    final subscription = _controller.stream.listen(
      listener.add,
      onError: listener.addError,
    );
    listener.onCancel = subscription.cancel;
  });
}

/// Rezepte im Speicher. Mit [writeError] schlägt jedes Schreiben fehl.
class FakeRecipesRepository implements RecipesRepository {
  FakeRecipesRepository([List<Recipe> initial = const []])
    : recipes = ValueStream([...initial]);

  final ValueStream<List<Recipe>> recipes;
  Failure? writeError;
  var _nextId = 0;

  @override
  Stream<List<Recipe>> watchAll() => recipes.stream;

  @override
  String newId() => 'new-${_nextId++}';

  @override
  Future<void> create(Recipe recipe) async {
    if (writeError case final error?) throw error;
    recipes.value = [...recipes.value, recipe]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> update({required Recipe before, required Recipe after}) async {
    if (writeError case final error?) throw error;
    recipes.value = [
      for (final recipe in recipes.value)
        recipe.id == after.id ? after : recipe,
    ];
  }

  @override
  Future<void> setFavorite(String id, {required bool isFavorite}) async {
    if (writeError case final error?) throw error;
    recipes.value = [
      for (final recipe in recipes.value)
        recipe.id == id ? recipe.copyWith(isFavorite: isFavorite) : recipe,
    ];
  }

  @override
  Future<void> delete(String id) async {
    if (writeError case final error?) throw error;
    recipes.value = [
      for (final recipe in recipes.value)
        if (recipe.id != id) recipe,
    ];
  }
}

/// Liefert Bilder aus `test/fixtures/images/`; neue Bilder behalten ihren
/// lokalen Pfad.
class FakeImageStore implements ImageStore {
  final pending = ValueStream<Set<String>>({});
  final added = <String>[];
  final discarded = <StoredImage>[];
  var cleared = false;
  Failure? addError;

  @override
  Future<StoredImage> add({
    required String localPath,
    required String folder,
  }) async {
    if (addError case final error?) throw error;
    added.add(localPath);
    return StoredImage(path: localPath, thumbPath: localPath);
  }

  @override
  Future<File> file(String path) async => fileFor(path);

  static File fileFor(String path) =>
      File(path.contains('/') ? path : 'test/fixtures/images/$path');

  @override
  Stream<Set<String>> watchPending() => pending.stream;

  @override
  Future<void> discard(StoredImage image) async => discarded.add(image);

  @override
  Future<void> resume() async {}

  @override
  Future<void> clear() async => cleared = true;
}

class FakeUserProfileRepository implements UserProfileRepository {
  FakeUserProfileRepository([UserProfile? initial])
    : profile = ValueStream(initial);

  final ValueStream<UserProfile?> profile;

  /// Lässt das Speichern scheitern.
  Failure? writeError;

  /// Bestätigung des Servers, die auf sich warten lässt.
  Future<void>? serverAck;

  @override
  Stream<UserProfile?> watch() => profile.stream;

  @override
  Future<void> setDisplayName(String name) async {
    if (writeError case final error?) throw error;
    profile.value =
        profile.value?.copyWith(displayName: name) ??
        UserProfile(displayName: name);
    await serverAck;
  }

  @override
  Future<void> setPhoto(String? photoPath) async =>
      profile.value = profile.value?.copyWith(photoPath: photoPath);
}

/// Beantwortet jeden Import mit [handler].
class FakeRecipeImportRepository implements RecipeImportRepository {
  FakeRecipeImportRepository(this.handler);

  Future<ImportedRecipe> Function(ImportSource source) handler;
  final sources = <ImportSource>[];

  @override
  Future<ImportedRecipe> import(ImportSource source) {
    sources.add(source);
    return handler(source);
  }
}

/// Anmeldung im Speicher; [calls] protokolliert die Aufrufe, [error] lässt den
/// nächsten Aufruf scheitern.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([AuthUser? initial]) : user = ValueStream(initial);

  final ValueStream<AuthUser?> user;
  final calls = <String>[];
  Failure? error;

  /// Hält Aufrufe an, um den Ladezustand zu prüfen.
  Future<void>? pending;

  Future<void> _call(String name) async {
    calls.add(name);
    await pending;
    if (error case final error?) throw error;
  }

  @override
  Stream<AuthUser?> userChanges() => user.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _call('signIn $email');
    user.value = const AuthUser(uid: 'uid', emailVerified: true);
  }

  @override
  Future<String> register({
    required String email,
    required String password,
  }) async {
    await _call('register $email');
    user.value = const AuthUser(uid: 'uid', emailVerified: false);
    return 'uid';
  }

  @override
  Future<void> resetPassword(String email) => _call('resetPassword $email');

  @override
  Future<void> sendVerificationEmail(String uid) =>
      _call('sendVerificationEmail');

  @override
  Future<bool> reloadUser(String uid) async {
    await _call('reloadUser');
    return user.value?.emailVerified ?? false;
  }

  @override
  Future<void> reauthenticate({
    required String uid,
    required String password,
  }) => _call('reauthenticate');

  @override
  Future<void> signOut() async {
    await _call('signOut');
    user.value = null;
  }

  @override
  Future<void> deleteAccount(String uid) async {
    await _call('deleteAccount');
    user.value = null;
  }
}
