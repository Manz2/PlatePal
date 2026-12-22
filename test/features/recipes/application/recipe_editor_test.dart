import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/images/stored_image.dart';
import 'package:platepal/core/time/clock_provider.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/application/recipe_editor.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/fake_image_picking.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  late FakeRecipesRepository repository;
  late FakeImageStore images;
  late FakeImagePicking picking;
  late ProviderContainer container;
  final now = DateTime(2026, 5);

  setUp(() {
    repository = FakeRecipesRepository(sampleRecipes);
    images = FakeImageStore();
    picking = FakeImagePicking();
    container = ProviderContainer.test(
      overrides: [
        currentUidProvider.overrideWithValue('uid'),
        recipesRepositoryProvider.overrideWithValue(repository),
        imageStoreProvider.overrideWithValue(images),
        imagePickingProvider.overrideWithValue(picking),
        clockProvider.overrideWithValue(Clock.fixed(now)),
      ],
    );
  });

  Future<(RecipeEditor, ProviderSubscription<AsyncValue<RecipeEditorState?>>)>
  open({String? id}) async {
    final provider = recipeEditorProvider(recipeId: id);
    final subscription = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return (container.read(provider.notifier), subscription);
  }

  Recipe pizza() =>
      repository.recipes.value.singleWhere((recipe) => recipe.id == 'pizza');

  test('Änderungen eines anderen Geräts lassen den Entwurf stehen', () async {
    final (editor, subscription) = await open(id: 'pizza');
    editor.edit((draft) => draft.copyWith(title: 'Meine Pizza'));
    await repository.update(
      before: samplePizza,
      after: samplePizza.copyWith(description: 'Von nebenan'),
    );
    await pumpEventQueue();
    final state = subscription.read().value!;
    expect(state.draft.title, 'Meine Pizza');
    expect(state.before, samplePizza);
    expect(state.draft.description, samplePizza.description);
  });

  test('Speichern ohne Änderung schreibt nichts', () async {
    final (editor, _) = await open(id: 'pizza');
    repository.writeError = const Failure.permission();
    expect(editor.save(), isTrue);
    expect(pizza(), samplePizza);
  });

  test('Speichern setzt updatedAt und behält createdAt', () async {
    final (editor, _) = await open(id: 'pizza');
    editor.changeServings(1);
    expect(editor.save(), isTrue);
    expect(pizza(), samplePizza.copyWith(servings: 3, updatedAt: now));
  });

  test('Portionen gehen bis „Keine Angabe“ und zurück', () async {
    final (editor, subscription) = await open(id: 'pizza');
    editor
      ..changeServings(-1)
      ..changeServings(-1);
    expect(subscription.read().value!.draft.servings, isNull);
    editor.changeServings(1);
    expect(subscription.read().value!.draft.servings, 1);
  });

  test('Verwerfen gibt nur neue Bilder frei', () async {
    picking
      ..photo = '/neu.jpg'
      ..galleryImages = ['/a.jpg', '/b.jpg'];
    final (editor, subscription) = await open(id: 'pizza');
    await editor.takePhoto(PhotoSlot.cover);
    await editor.pickPhotos(PhotoSlot.attachments);
    expect(subscription.read().value!.draft.attachments, hasLength(4));
    subscription.close();
    await pumpEventQueue();
    expect(images.discarded.map((image) => image.path), [
      '/neu.jpg',
      '/a.jpg',
      '/b.jpg',
    ]);
  });

  test('nach dem Speichern bleiben verwendete Bilder', () async {
    picking.photo = '/eins.jpg';
    final (editor, subscription) = await open(id: 'pizza');
    await editor.takePhoto(PhotoSlot.cover);
    picking.photo = '/zwei.jpg';
    await editor.takePhoto(PhotoSlot.cover);
    editor.save();
    subscription.close();
    await pumpEventQueue();
    expect(pizza().cover?.path, '/zwei.jpg');
    expect(images.discarded.map((image) => image.path), ['/eins.jpg']);
  });

  test('höchstens acht Anhänge', () async {
    const image = StoredImage(path: '/x.jpg', thumbPath: '/x.jpg');
    final (editor, subscription) = await open(id: 'pizza');
    editor.edit((draft) => draft.copyWith(attachments: List.filled(6, image)));
    picking.galleryImages = ['/a.jpg', '/b.jpg', '/c.jpg'];
    await editor.pickPhotos(PhotoSlot.attachments);
    expect(picking.calls, ['pickImages 2']);
    expect(subscription.read().value!.draft.attachments, hasLength(8));
    await editor.pickPhotos(PhotoSlot.attachments);
    expect(picking.calls, hasLength(1));
  });

  test('ein Bildfehler steht am richtigen Platz und verschwindet', () async {
    picking
      ..photo = '/a.jpg'
      ..failure = const Failure.permission();
    final (editor, subscription) = await open();
    await editor.takePhoto(PhotoSlot.attachments);
    expect(subscription.read().value!.photoError, (
      slot: PhotoSlot.attachments,
      failure: const Failure.permission(),
    ));
    picking.failure = null;
    await editor.takePhoto(PhotoSlot.attachments);
    expect(subscription.read().value!.photoError, isNull);
    expect(subscription.read().value!.addingTo, isNull);
  });

  test('ein gelöschtes Rezept ergibt keinen Entwurf', () async {
    final (_, subscription) = await open(id: 'weg');
    expect(subscription.read().value, isNull);
  });

  test('Rückgängig nach dem Löschen holt den neuesten Stand zurück', () async {
    final (editor, _) = await open(id: 'pizza');
    final newer = samplePizza.copyWith(description: 'Von nebenan');
    await repository.update(before: samplePizza, after: newer);
    await pumpEventQueue();
    editor.delete();
    container.read(recipeActionsProvider.notifier).undoDelete();
    expect(pizza(), newer);
  });
}
