import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:path/path.dart' as p;

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/images/image_compressor.dart';
import '../../../core/images/remote_images.dart';
import '../domain/imported_recipe.dart';
import '../domain/recipe_import_repository.dart';
import 'recipe_import_response.dart';

/// Lädt Fotos hoch und ruft die Callable `recipeImport` auf
/// (docs/architecture/11-ai-import.md).
final class FirebaseRecipeImportRepository implements RecipeImportRepository {
  FirebaseRecipeImportRepository({
    required this.uid,
    required this._functions,
    required this._compressor,
    required this._remote,
    required this._logger,
    required this._temporaryDirectory,
    this._newId = newImageId,
  });

  static const callable = 'recipeImport';

  /// Etwas länger als das Zeitlimit der Function (60 s).
  static const timeout = Duration(seconds: 70);

  final String uid;
  final FirebaseFunctions _functions;
  final ImageCompressor _compressor;
  final RemoteImages _remote;
  final AppLogger _logger;
  final Future<Directory> Function() _temporaryDirectory;
  final String Function() _newId;

  @override
  Future<ImportedRecipe> import(ImportSource source) async {
    try {
      return await switch (source) {
        PhotoSource(:final localPaths) => _importPhotos(localPaths),
        LinkSource(:final url) => _call({'url': '$url'}),
      };
    } on FirebaseFunctionsException catch (error, stack) {
      Error.throwWithStackTrace(_failure(error, stack, source), stack);
    } on Object catch (error, stack) {
      Error.throwWithStackTrace(
        error is Failure ? error : Failure.unexpected(error, stack),
        stack,
      );
    }
  }

  Future<ImportedRecipe> _importPhotos(List<String> localPaths) async {
    if (localPaths.isEmpty || localPaths.length > ImportSource.maxPhotos) {
      throw ArgumentError.value(localPaths.length, 'localPaths');
    }
    final folder = 'users/$uid/imports/${_newId()}';
    final paths = [
      for (var index = 0; index < localPaths.length; index++)
        '$folder/$index.jpg',
    ];
    final started = <String>[];
    try {
      await _uploadAll(localPaths, paths, started);
      return await _call({'imagePaths': paths});
    } on Object {
      // Bricht der Aufruf ab, hat die Function vielleicht nie aufgeräumt.
      unawaited(_deleteAll(started));
      rethrow;
    }
  }

  Future<void> _uploadAll(
    List<String> localPaths,
    List<String> paths,
    List<String> started,
  ) async {
    final temporary = await (await _temporaryDirectory()).createTemp('import');
    try {
      for (final (index, path) in paths.indexed) {
        final small = File(p.join(temporary.path, '$index.jpg'));
        await _compressor.compress(
          source: localPaths[index],
          target: small.path,
          maxEdge: imageMaxEdge,
        );
        started.add(path);
        await _remote.upload(path, small);
      }
    } finally {
      await temporary.delete(recursive: true);
    }
  }

  Future<ImportedRecipe> _call(Map<String, Object?> request) async {
    final response = await _functions
        .httpsCallable(
          callable,
          options: HttpsCallableOptions(timeout: timeout),
        )
        .call<Object?>(request);
    try {
      return readImportResponse(response.data);
    } on FormatException catch (error, stack) {
      _logger.error('Antwort des KI-Imports unlesbar', error, stack);
      throw const Failure.recipeImport(ImportFailureReason.unavailable);
    }
  }

  Future<void> _deleteAll(List<String> paths) async {
    for (final path in paths) {
      try {
        await _remote.delete(path);
      } on NotFoundFailure {
        _logger.info('Importfoto war schon gelöscht');
      } on Failure catch (failure, stack) {
        _logger.warning('Importfoto nicht gelöscht', failure, stack);
      }
    }
  }

  Failure _failure(
    FirebaseFunctionsException error,
    StackTrace stack,
    ImportSource source,
  ) {
    final reason = switch (error.details) {
      {'reason': final String reason} => reason,
      _ => null,
    };
    return switch ((error.code, reason)) {
      ('unauthenticated' || 'permission-denied', _) =>
        const Failure.permission(),
      ('resource-exhausted', 'quota') => const Failure.recipeImport(
        ImportFailureReason.quotaExceeded,
      ),
      ('not-found', 'no_recipe') => const Failure.recipeImport(
        ImportFailureReason.noRecipe,
      ),
      ('failed-precondition', 'page_unreachable') => const Failure.recipeImport(
        ImportFailureReason.pageUnreachable,
      ),
      // Die Function lehnt zum Beispiel Links ohne https ab.
      ('invalid-argument', _) when source is LinkSource =>
        const Failure.recipeImport(ImportFailureReason.pageUnreachable),
      ('unavailable', 'model') => const Failure.recipeImport(
        ImportFailureReason.unavailable,
      ),
      // Ohne Grund kommt der Fehler nicht aus der Function: Android meldet
      // fehlendes Netz als `unavailable`, iOS als `unknown`.
      ('unavailable' || 'unknown', null) => const Failure.network(),
      (
        'deadline-exceeded' ||
            'internal' ||
            'resource-exhausted' ||
            'not-found',
        _,
      ) =>
        const Failure.recipeImport(ImportFailureReason.unavailable),
      _ => Failure.unexpected(error, stack),
    };
  }
}
