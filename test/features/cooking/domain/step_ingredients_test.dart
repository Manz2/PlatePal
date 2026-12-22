import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/cooking/domain/step_ingredients.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/sample_recipes.dart';

void main() {
  List<String> find(String step, List<String> names) => [
    for (final index in ingredientsInStep(step, [
      for (final name in names) Ingredient(name: name),
    ]))
      names[index],
  ];

  test('Beispielrezept', () {
    final found = [
      for (final step in samplePizza.steps)
        [
          for (final index in ingredientsInStep(step, samplePizza.ingredients))
            samplePizza.ingredients[index].name,
        ],
    ];
    expect(found, [
      <String>[],
      ['Passierte Tomaten', 'Knoblauch', 'Olivenöl', 'Salz'],
      ['Pizzateig'],
      ['Mozzarella'],
      ['Blattspinat', 'Ricotta', 'Olivenöl'],
    ]);
  });

  final hits = <(String, String)>[
    ('Tomaten schneiden', 'Passierte Tomaten'),
    ('Eine Tomate schneiden', 'Tomaten'),
    ('Die Zwiebel würfeln', 'Zwiebeln, gewürfelt'),
    ('Zwiebeln würfeln', 'Rote Zwiebel'),
    ('Das Ei trennen', 'Eier'),
    ('Eier verquirlen', 'Ei'),
    ('Äpfel schälen', 'Apfel'),
    ('Spinat dazugeben', 'Blattspinat'),
    ('Öl erhitzen', 'Olivenöl zum Braten'),
    ('Mit Pfeffer abschmecken', 'Salz und Pfeffer'),
    ('Nudeln salzen', 'Salz'),
    ('Tomaten dazu', 'Tomaten gehackt'),
    ('Tomaten dazu', 'Tomaten (1 Dose)'),
    ('Soße mit Kase bestreuen', 'Käse'),
    ('Chop the onion', '2 red onions'),
    ('Add the tomatoes', 'tomato'),
    ('Fold in the berries', 'Berry'),
    ('Add garlic', 'Cloves of garlic'),
    ('Beat the eggs', 'egg'),
    ('Sprinkle with parsley', 'parsley chopped'),
  ];
  for (final (step, name) in hits) {
    test('„$step“ nennt $name', () => expect(find(step, [name]), [name]));
  }

  final misses = <(String, String)>[
    ('In einen Eimer geben', 'Ei'),
    ('Alles einrühren', 'Ei'),
    ('Alles einrühren', 'Eier'),
    ('Mit Eis servieren', 'Ei'),
    ('Den Reis kochen', 'Ei'),
    ('Den Reis kochen', 'Eis'),
    ('Rote Bete schälen', 'Rote Linsen'),
    ('Wein angießen', 'Schwein'),
    ('Nudelwasser aufheben', 'Wasser'),
    ('In der Pfanne braten', 'Öl zum Braten'),
    ('Boil the noodles', 'oil'),
    ('Serve on a plate', 'Tea'),
  ];
  for (final (step, name) in misses) {
    test(
      '„$step“ nennt $name nicht',
      () => expect(find(step, [name]), isEmpty),
    );
  }

  test('der genaue Name geht vor dem Oberbegriff', () {
    expect(find('Zucker dazugeben', ['Puderzucker', 'Zucker']), ['Zucker']);
    expect(find('Add sesame oil', ['Olive oil', 'Sesame oil']), ['Sesame oil']);
    expect(find('Add the oil', ['Olive oil', 'Sesame oil']), hasLength(2));
  });

  test('jede Zutat steht einmal da, in der Reihenfolge des Rezepts', () {
    expect(find('Salz zum Mehl, dann noch mehr Salz', ['Mehl', 'Salz']), [
      'Mehl',
      'Salz',
    ]);
  });

  test('leere Namen stören nicht', () {
    expect(find('Salz dazu', ['', '(optional)', 'Salz']), ['Salz']);
  });
}
