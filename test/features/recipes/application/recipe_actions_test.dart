import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  late FakeRecipesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeRecipesRepository(sampleRecipes);
    container = ProviderContainer.test(
      overrides: [
        currentUidProvider.overrideWithValue('uid'),
        recipesRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  RecipeActions actions() => container.read(recipeActionsProvider.notifier);

  test('Rückgängig stellt ein gelöschtes Rezept wieder her', () {
    actions().delete(samplePizza);
    expect(repository.recipes.value, isNot(contains(samplePizza)));
    expect(container.read(recipeActionsProvider).deleted, samplePizza);

    actions().undoDelete();
    expect(repository.recipes.value, sampleRecipes);
    expect(container.read(recipeActionsProvider).deleted, isNull);
  });

  test('ein abgelehnter Schreibvorgang steht als Fehler im Zustand', () async {
    repository.writeError = const Failure.permission();
    actions().setFavorite('pizza', isFavorite: false);
    await pumpEventQueue();
    expect(
      container.read(recipeActionsProvider).failure,
      const Failure.permission(),
    );

    repository.writeError = null;
    actions().setFavorite('pizza', isFavorite: false);
    expect(container.read(recipeActionsProvider).failure, isNull);
  });

  test('nach abgelehntem Löschen gibt es kein Rückgängig mehr', () async {
    repository.writeError = const Failure.permission();
    actions().delete(samplePizza);
    await pumpEventQueue();
    expect(container.read(recipeActionsProvider).deleted, isNull);
  });
}
