import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../domain/imported_recipe.dart';
import 'recipe_import_providers.dart';

part 'recipe_import.freezed.dart';
part 'recipe_import.g.dart';

/// Foto und Link haben je einen eigenen Import, damit der Wechsel von einem
/// zum anderen nichts vermischt.
enum ImportKind { photo, link }

@freezed
sealed class RecipeImportState with _$RecipeImportState {
  const factory RecipeImportState.idle() = ImportIdle;
  const factory RecipeImportState.running(ImportSource source) = ImportRunning;
  const factory RecipeImportState.failed(ImportSource source, Failure failure) =
      ImportFailed;

  /// Das Ergebnis liegt in `importResultProvider`.
  const factory RecipeImportState.done(ImportSource source) = ImportDone;
}

/// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
/// spätes Ergebnis verworfen.
@riverpod
class RecipeImport extends _$RecipeImport {
  var _run = 0;

  @override
  RecipeImportState build(ImportKind kind) => const RecipeImportState.idle();

  Future<void> start(ImportSource source) async {
    final repository = ref.read(recipeImportRepositoryProvider);
    if (repository == null) return;
    final logger = ref.read(appLoggerProvider);
    final run = ++_run;
    state = RecipeImportState.running(source);
    try {
      final result = await repository.import(source);
      if (!_isCurrent(run)) return;
      ref.read(importResultProvider.notifier).set(switch (source) {
        LinkSource(:final url) when result.sourceUrl == null => result.copyWith(
          sourceUrl: url.toString(),
        ),
        _ => result,
      });
      state = RecipeImportState.done(source);
    } on Failure catch (failure, stackTrace) {
      if (!_isCurrent(run)) return;
      if (failure is UnexpectedFailure) {
        logger.error('Import fehlgeschlagen', failure, stackTrace);
      }
      state = RecipeImportState.failed(source, failure);
    }
  }

  Future<void> retry() async {
    if (state case ImportFailed(:final source)) await start(source);
  }

  void cancel() {
    _run++;
    state = const RecipeImportState.idle();
  }

  bool _isCurrent(int run) => ref.mounted && run == _run;
}
