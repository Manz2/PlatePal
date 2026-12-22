import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/cooking/application/checked_ingredients.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  test('Haken bleiben je Rezept, bis sich dessen Zutaten ändern', () async {
    final recipes = FakeRecipesRepository(sampleRecipes);
    final container = ProviderContainer.test(
      overrides: [
        currentUidProvider.overrideWithValue('uid'),
        recipesRepositoryProvider.overrideWithValue(recipes),
      ],
    );
    // Der Stand läuft durch drei Provider.
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await container.pump();
      }
    }

    final pizza = checkedIngredientsProvider('pizza');
    container.listen(pizza, (_, _) {});
    container.listen(recipesProvider, (_, _) {});
    await container.read(recipesProvider.future);
    await settle();

    container.read(pizza.notifier)
      ..toggle(1)
      ..toggle(3)
      ..toggle(1);
    expect(container.read(pizza), {3});
    expect(container.read(checkedIngredientsProvider('bowl')), isEmpty);

    // Gleiche Zutaten in neuen Objekten, wie nach jeder Änderung am Rezept.
    await recipes.setFavorite('pizza', isFavorite: false);
    await recipes.update(
      before: samplePizza,
      after: samplePizza.copyWith(ingredients: [...samplePizza.ingredients]),
    );
    await settle();
    expect(container.read(pizza), {3});

    await recipes.update(
      before: samplePizza,
      after: samplePizza.copyWith(
        ingredients: [
          const Ingredient(name: 'Basilikum'),
          ...samplePizza.ingredients,
        ],
      ),
    );
    await settle();
    expect(container.read(pizza), isEmpty);
  });
}
