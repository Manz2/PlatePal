import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/features/recipe_import/application/import_photos.dart';
import 'package:platepal/features/recipe_import/application/recipe_import.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';

import '../../../helpers/fake_image_picking.dart';
import '../../../helpers/fakes.dart';

void main() {
  late List<Completer<ImportedRecipe>> answers;
  late FakeImagePicking picking;
  late ProviderContainer container;
  final provider = recipeImportProvider(ImportKind.link);
  final source = ImportSource.link(Uri.parse('https://beispiel.de/pizza'));

  setUp(() {
    answers = [];
    picking = FakeImagePicking();
    container = ProviderContainer.test(
      overrides: [
        imagePickingProvider.overrideWithValue(picking),
        recipeImportRepositoryProvider.overrideWithValue(
          FakeRecipeImportRepository((_) {
            final answer = Completer<ImportedRecipe>();
            answers.add(answer);
            return answer.future;
          }),
        ),
      ],
    )..listen(provider, (_, _) {});
  });

  RecipeImport import() => container.read(provider.notifier);

  test('Erfolg legt das Ergebnis samt Link bereit', () async {
    final done = import().start(source);
    expect(container.read(provider), RecipeImportState.running(source));
    answers.single.complete(const ImportedRecipe(title: 'Pizza'));
    await done;
    expect(container.read(provider), RecipeImportState.done(source));
    expect(
      container.read(importResultProvider),
      const ImportedRecipe(
        title: 'Pizza',
        sourceUrl: 'https://beispiel.de/pizza',
      ),
    );
  });

  test('nach dem Abbrechen zählt ein spätes Ergebnis nicht mehr', () async {
    final done = import().start(source);
    import().cancel();
    answers.single.complete(const ImportedRecipe(title: 'Pizza'));
    await done;
    expect(container.read(provider), const RecipeImportState.idle());
    expect(container.read(importResultProvider), isNull);
  });

  test('ein alter Fehler stört den neuen Versuch nicht', () async {
    final first = import().start(source);
    final second = import().start(source);
    answers.first.completeError(const Failure.network());
    await first;
    expect(container.read(provider), RecipeImportState.running(source));
    answers.last.complete(const ImportedRecipe(title: 'Pizza'));
    await second;
    expect(container.read(provider), isA<ImportDone>());
  });

  test('Noch mal versuchen nimmt dieselbe Quelle', () async {
    final first = import().start(source);
    answers.single.completeError(const Failure.network());
    await first;
    expect(
      container.read(provider),
      RecipeImportState.failed(source, const Failure.network()),
    );
    unawaited(import().retry());
    expect(container.read(provider), RecipeImportState.running(source));
    expect(answers, hasLength(2));
  });

  test('ein von Android verlorenes Foto ersetzt die Kamera', () async {
    picking.lost = ['/verloren.jpg'];
    final photos = container.read(importPhotosProvider.notifier);
    expect(await photos.fromCamera(), isTrue);
    expect(picking.calls, isEmpty);
    expect(photos.take(), ['/verloren.jpg']);
    expect(photos.take(), isEmpty);
    expect(await photos.fromCamera(), isFalse);
    expect(picking.calls, ['takePhoto']);
  });
}
