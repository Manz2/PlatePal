import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/domain/recipe_search.dart';

Recipe _recipe(
  String title, {
  String description = '',
  List<String> ingredients = const [],
  Set<Diet> diets = const {},
  int day = 1,
}) => Recipe(
  id: title,
  title: title,
  description: description,
  ingredients: [for (final name in ingredients) Ingredient(name: name)],
  diets: diets,
  createdAt: DateTime(2026, 1, day),
  updatedAt: DateTime(2026, 1, day),
);

List<String> _search(
  List<Recipe> recipes,
  String query, {
  Set<Diet> diets = const {},
}) => [
  for (final hit in searchRecipes([
    for (final recipe in recipes) SearchableRecipe(recipe),
  ], RecipeFilter(query: query, diets: diets)))
    hit.recipe.title,
];

void main() {
  test('Umlaute, ß und Akzente sind in jeder Schreibweise gleich', () {
    for (final text in ['Käse', 'Kaese', 'Kase', 'KÄSE', 'Ka\u0308se']) {
      for (final query in ['käse', 'kaese', 'kase', 'KÄS', 'ka\u0308se']) {
        expect(_search([_recipe(text)], query), [text], reason: '$query/$text');
      }
    }
    expect(_search([_recipe('Weißwurst')], 'weisswurst'), ['Weißwurst']);
    expect(_search([_recipe('Weisswurst')], 'weiß'), ['Weisswurst']);
    expect(_search([_recipe('Crème brûlée')], 'creme brulee'), [
      'Crème brûlée',
    ]);
  });

  test('ae, oe und ue mitten im Wort stören die Suche nicht', () {
    expect(_search([_recipe('Kakaoeis')], 'eis'), ['Kakaoeis']);
    expect(_search([_recipe('Neue Quellen')], 'quelle'), ['Neue Quellen']);
    expect(_search([_recipe('Abenteuer')], 'euer'), ['Abenteuer']);
  });

  test('alle Wörter müssen vorkommen, egal wo', () {
    final recipes = [
      _recipe('Pizza', ingredients: ['Blattspinat']),
      _recipe('Spinatsuppe'),
    ];
    expect(_search(recipes, '  spinat   pizza '), ['Pizza']);
    expect(_search(recipes, 'spinat lachs'), isEmpty);
    expect(_search(recipes, '   '), ['Pizza', 'Spinatsuppe']);
  });

  test('Titeltreffer stehen vor Treffern in Beschreibung und Zutaten', () {
    final recipes = [
      _recipe('Suppe', description: 'Mit Tomaten'),
      _recipe('Salat', ingredients: ['Tomaten']),
      _recipe('Tomatenreis'),
    ];
    expect(_search(recipes, 'tomate'), ['Tomatenreis', 'Suppe', 'Salat']);
  });

  test('alle gewählten Ernährungsweisen müssen passen', () {
    final recipes = [
      _recipe('Vegan', diets: {Diet.vegan}),
      _recipe('Vegetarisch', diets: {Diet.vegetarian}),
      _recipe('Beides', diets: {Diet.vegetarian, Diet.glutenFree}),
      _recipe('Fleisch'),
    ];
    expect(_search(recipes, '', diets: {Diet.vegetarian}), [
      'Vegan',
      'Vegetarisch',
      'Beides',
    ]);
    expect(_search(recipes, '', diets: {Diet.vegetarian, Diet.glutenFree}), [
      'Beides',
    ]);
    expect(_search(recipes, '', diets: {Diet.vegan}), ['Vegan']);
  });

  test('Sortierung nach deutschem Alphabet und nach Datum', () {
    final items = [
      for (final (index, title) in [
        'Zimtschnecken',
        'Äpfel im Schlafrock',
        'apfelkuchen',
        'Öltorte',
        'Obstsalat',
      ].indexed)
        SearchableRecipe(_recipe(title, day: index + 1)),
    ];
    List<String> titles() => [for (final item in items) item.recipe.title];

    items.sort(compareByTitle);
    expect(titles(), [
      'Äpfel im Schlafrock',
      'apfelkuchen',
      'Obstsalat',
      'Öltorte',
      'Zimtschnecken',
    ]);
    items.sort(compareByNewest);
    expect(titles().first, 'Obstsalat');
    expect(titles().last, 'Zimtschnecken');
  });

  test('ein gelöschtes Rezept bleibt trotz Suche und Filter sichtbar', () {
    final hits = searchRecipes([
      SearchableRecipe(_recipe('Pizza'), isDeleted: true),
      SearchableRecipe(_recipe('Nudeln')),
    ], const RecipeFilter(query: 'suppe', diets: {Diet.vegan}));
    expect(hits.single.recipe.title, 'Pizza');
  });
}
