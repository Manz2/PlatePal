import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipe_import/data/recipe_import_response.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

void main() {
  test('gemeinsame Beispielantwort geht vollständig auf', () {
    final json = jsonDecode(
      File('test/fixtures/recipe_import_response.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final recipe = readImportResponse(json);
    final ingredients = json['ingredients'] as List;
    expect(recipe.title, json['title']);
    expect(recipe.servings, json['servings']);
    expect(recipe.ingredients, hasLength(ingredients.length));
    expect(recipe.steps, hasLength((json['steps'] as List).length));
    expect(recipe.diets, hasLength((json['diets'] as List).length));
    for (final (index, item) in recipe.ingredients.indexed) {
      final raw = ingredients[index] as Map;
      expect(item.ingredient.name, raw['name']);
      expect(item.ingredient.quantity, raw['quantity']);
      expect(item.ingredient.rawAmount, raw['rawAmount']);
      expect(item.uncertain, raw['uncertain']);
    }
  });

  test('Unbrauchbares fällt weg, zu Langes wird gekürzt', () {
    final recipe = readImportResponse({
      'title': ' ${'x' * 300} ',
      'description': null,
      'servings': 500,
      'totalMinutes': 0,
      'ingredients': [
        'Mehl',
        {'name': ' '},
        {'name': 'Milch', 'quantity': -1, 'unit': ''},
        {'name': 'Eier', 'quantity': 2},
        {'name': 'Öl', 'quantity': 1.5, 'unit': 'EL', 'uncertain': 'ja'},
      ],
      'steps': [
        {'text': ''},
        {'text': 'Rühren.', 'uncertain': true},
      ],
      'diets': ['vegan', 'paleo', 7],
      'sourceUrl': 'javascript:alert(1)',
    });
    expect(recipe.title, hasLength(Recipe.maxTitleLength));
    expect(recipe.description, '');
    expect(recipe.servings, isNull);
    expect(recipe.totalMinutes, isNull);
    expect(recipe.ingredients.map((it) => it.ingredient), const [
      Ingredient(name: 'Milch'),
      Ingredient(name: 'Eier', quantity: 2, rawAmount: '2'),
      Ingredient(name: 'Öl', quantity: 1.5, unit: 'EL', rawAmount: '1.5 EL'),
    ]);
    expect(recipe.steps.single.uncertain, isTrue);
    expect(recipe.diets, {Diet.vegan});
    expect(recipe.sourceUrl, isNull);
  });

  test('falscher Aufbau ist ein Formatfehler', () {
    expect(() => readImportResponse(null), throwsFormatException);
    expect(() => readImportResponse('Pizza'), throwsFormatException);
    expect(
      () => readImportResponse({'title': 'x', 'steps': 'Rühren'}),
      throwsFormatException,
    );
  });

  test('ohne jeden Inhalt gibt es kein Rezept', () {
    expect(
      () => readImportResponse({'title': '', 'ingredients': <Object>[]}),
      throwsA(const Failure.recipeImport(ImportFailureReason.noRecipe)),
    );
  });
}
