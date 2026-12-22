import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/application/recipe_list_pending.dart';
import 'package:platepal/features/recipes/application/recipe_list_providers.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/fake_prefs.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  late FakeRecipesRepository repository;
  late FakeImageStore images;
  late ProviderContainer container;

  setUp(() {
    repository = FakeRecipesRepository(sampleRecipes);
    images = FakeImageStore();
    container = ProviderContainer.test(
      overrides: [
        currentUidProvider.overrideWithValue('uid'),
        sharedPreferencesProvider.overrideWithValue(FakePrefs()),
        imageStoreProvider.overrideWithValue(images),
        recipesRepositoryProvider.overrideWithValue(repository),
      ],
    )..listen(recipeListProvider, (_, _) {});
  });

  List<(String, bool)> shown() => [
    for (final item in container.read(recipeListProvider).requireValue)
      (item.recipe.id, item.isDeleted),
  ];

  test('Gelöschtes steht in jeder Sortierung an seiner alten Stelle', () async {
    await pumpEventQueue();
    final before = shown();
    final bowl = sampleRecipes.firstWhere((recipe) => recipe.id == 'bowl');
    container.read(recipeActionsProvider.notifier).delete(bowl);
    await pumpEventQueue();
    expect(shown().indexOf(('bowl', true)), before.indexOf(('bowl', false)));

    await container
        .read(deviceSettingsProvider.notifier)
        .setRecipeSort(RecipeSort.title);
    expect(shown().map((item) => item.$1), [
      'asiatisch',
      'gulasch',
      'bowl',
      'pizza',
      'schnitzel',
      'spaghetti',
    ]);

    container.read(recipeActionsProvider.notifier).undoDelete();
    await pumpEventQueue();
    expect(shown(), contains(('bowl', false)));
    expect(shown(), isNot(contains(('bowl', true))));
  });

  test('erkennt, dass nur der Filter Treffer verbirgt', () async {
    await pumpEventQueue();
    container.listen(recipeListHiddenByFilterProvider, (_, _) {});
    final filter = container.read(recipeListFilterProvider.notifier)
      ..setQuery('gulasch')
      ..setDiets({Diet.vegan});
    expect(shown(), isEmpty);
    expect(container.read(recipeListHiddenByFilterProvider), isTrue);
    filter.setQuery('lasagne');
    expect(container.read(recipeListHiddenByFilterProvider), isFalse);
  });

  test('wartend sind ungesendete Änderungen und fehlende Bilder', () async {
    container.listen(pendingRecipesProvider, (_, _) {});
    images.pending.value = {'gulasch.jpg', 'kasa.jpg'};
    repository.recipes.value = [
      for (final recipe in sampleRecipes)
        recipe.copyWith(
          hasPendingWrites: recipe.id == 'bowl' || recipe.id == 'pizza',
        ),
    ];
    await pumpEventQueue();
    expect(
      [
        for (final pending in container.read(pendingRecipesProvider))
          (pending.recipe.id, pending.changed, pending.images),
      ],
      [('pizza', true, true), ('gulasch', false, true), ('bowl', true, false)],
    );
  });
}
