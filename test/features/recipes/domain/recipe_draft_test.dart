import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/domain/recipe_draft.dart';

import '../../../helpers/sample_recipes.dart';

void main() {
  final now = DateTime(2026, 2);

  RecipeDraft filled() => RecipeDraft.blank(title: 'Brot').copyWith(
    ingredients: const [
      IngredientDraft(key: 0, name: ' Mehl ', amount: '500 g'),
      IngredientDraft(key: 1),
    ],
    steps: const [
      StepDraft(key: 2),
      StepDraft(key: 3, text: ' Kneten. '),
    ],
  );

  test('ein unverändertes Rezept bleibt beim Hin und Her gleich', () {
    final draft = RecipeDraft.fromRecipe(samplePizza);
    expect(draft.applyTo(samplePizza, initial: draft), samplePizza);
    expect(draft.differsFrom(draft), isFalse);
    expect(
      draft.toRecipe(id: 'neu', now: now).ingredients,
      samplePizza.ingredients,
    );
  });

  test('neue Rezepte: leere Zeilen fallen weg, Mengen werden erkannt', () {
    final recipe = filled().toRecipe(id: 'neu', now: now);
    expect(
      recipe,
      Recipe(
        id: 'neu',
        title: 'Brot',
        createdAt: now,
        updatedAt: now,
        ingredients: const [
          Ingredient(
            name: 'Mehl',
            rawAmount: '500 g',
            quantity: 500,
            unit: 'g',
          ),
        ],
        steps: const ['Kneten.'],
      ),
    );
  });

  test('nur geänderte Felder landen auf dem Rezept', () {
    // Alte Daten mit Leerraum bleiben, wie sie sind.
    final before = samplePizza.copyWith(description: ' alt ');
    final initial = RecipeDraft.fromRecipe(before);
    final after = initial
        .copyWith(title: 'Pizza')
        .applyTo(before, initial: initial);
    expect(after, before.copyWith(title: 'Pizza'));
  });

  test('Bild und Angaben lassen sich entfernen', () {
    final initial = RecipeDraft.fromRecipe(samplePizza);
    final after = initial
        .copyWith(cover: null, servings: null, totalMinutes: null)
        .applyTo(samplePizza, initial: initial);
    expect(after.cover, isNull);
    expect(after.servings, isNull);
    expect(after.totalMinutes, isNull);
  });

  test('die Menge der KI gilt, bis der Mengentext sich ändert', () {
    const row = IngredientDraft(
      key: 0,
      name: 'Mehl',
      amount: 'zwei Tassen',
      source: Ingredient(
        name: 'Mel',
        rawAmount: 'zwei Tassen',
        quantity: 2,
        unit: 'Tassen',
      ),
    );
    expect(
      row.toIngredient(),
      const Ingredient(
        name: 'Mehl',
        rawAmount: 'zwei Tassen',
        quantity: 2,
        unit: 'Tassen',
      ),
    );
    expect(
      row.copyWith(amount: 'etwas').toIngredient(),
      const Ingredient(name: 'Mehl', rawAmount: 'etwas'),
    );
  });

  test('der Import übernimmt Markierungen und hält die Grenzen ein', () {
    final draft = RecipeDraft.fromImport(
      ImportedRecipe(
        title: 'x' * 300,
        servings: 500,
        ingredients: const [
          ImportedIngredient(
            ingredient: Ingredient(name: 'Mehl'),
            uncertain: true,
          ),
        ],
        steps: [for (var i = 0; i < 250; i++) ImportedStep(text: '$i')],
      ),
    );
    expect(draft.title, hasLength(Recipe.maxTitleLength));
    expect(draft.servings, Recipe.maxServings);
    expect(draft.steps, hasLength(Recipe.maxSteps));
    expect(draft.hasUncertain, isTrue);
    final keys = [
      ...draft.ingredients.map((row) => row.key),
      ...draft.steps.map((row) => row.key),
    ];
    expect(keys.toSet(), hasLength(keys.length));
    expect(keys, isNot(contains(draft.nextKey)));
  });

  test('meldet, was fehlt', () {
    final blank = RecipeDraft.blank();
    expect(blank.issues(initial: blank), {
      DraftIssue.title,
      DraftIssue.ingredients,
      DraftIssue.steps,
    });
    expect(filled().issues(initial: blank), isEmpty);
    expect(
      filled()
          .copyWith(
            ingredients: const [IngredientDraft(key: 0, amount: '2 EL')],
          )
          .issues(initial: blank),
      {DraftIssue.ingredientName},
    );
  });

  test('ein Link wird nur geprüft, wenn er hier geändert wurde', () {
    final old = filled().copyWith(sourceUrl: 'Omas Buch');
    expect(old.issues(initial: old), isEmpty);
    expect(old.copyWith(sourceUrl: 'Opas Buch').issues(initial: old), {
      DraftIssue.link,
    });
    expect(
      filled()
          .copyWith(sourceUrl: 'beispiel.de')
          .toRecipe(id: 'neu', now: now)
          .sourceUrl,
      'https://beispiel.de',
    );
  });

  test('leere Zeilen zählen nicht als Änderung, Reihenfolge schon', () {
    final initial = RecipeDraft.fromRecipe(samplePizza);
    expect(initial.addIngredient().addStep().differsFrom(initial), isFalse);
    expect(
      initial
          .copyWith(steps: initial.steps.reversed.toList())
          .differsFrom(initial),
      isTrue,
    );
  });
}
