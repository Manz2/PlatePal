import 'package:platepal/core/images/stored_image.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

/// Bild aus `test/fixtures/images/`; siehe `FakeImageStore`.
StoredImage sampleImage(String name) =>
    StoredImage(path: '$name.jpg', thumbPath: '$name.jpg');

final samplePizza = Recipe(
  id: 'pizza',
  title: 'Pizza mit Spinat und Ricotta',
  description:
      'Knusprig, schnell belegt, der Spinat kommt erst zum Schluss drauf.',
  servings: 2,
  totalMinutes: 40,
  ingredients: const [
    Ingredient(
      name: 'Pizzateig',
      rawAmount: '1 Kugel',
      quantity: 1,
      unit: 'Kugel',
    ),
    Ingredient(
      name: 'Passierte Tomaten',
      rawAmount: '150 g',
      quantity: 150,
      unit: 'g',
    ),
    Ingredient(
      name: 'Blattspinat',
      rawAmount: '100 g',
      quantity: 100,
      unit: 'g',
    ),
    Ingredient(name: 'Ricotta', rawAmount: '125 g', quantity: 125, unit: 'g'),
    Ingredient(
      name: 'Mozzarella',
      rawAmount: '125 g',
      quantity: 125,
      unit: 'g',
    ),
    Ingredient(
      name: 'Knoblauch',
      rawAmount: '1 Zehe',
      quantity: 1,
      unit: 'Zehe',
    ),
    Ingredient(name: 'Olivenöl', rawAmount: '2 EL', quantity: 2, unit: 'EL'),
    Ingredient(name: 'Salz', rawAmount: 'etwas'),
  ],
  steps: const [
    'Den Ofen mit dem Blech auf 250 Grad vorheizen.',
    'Tomaten mit Olivenöl, Knoblauch und etwas Salz verrühren.',
    'Den Teig rund ausziehen und dünn mit der Soße bestreichen.',
    'Mozzarella darüber zupfen und die Pizza 10 Minuten backen.',
    'Blattspinat mit etwas Öl mischen und mit dem Ricotta auf die heiße '
        'Pizza geben.',
  ],
  diets: const {Diet.vegetarian},
  cover: sampleImage('pizza'),
  attachments: [sampleImage('kasa'), sampleImage('steak')],
  isFavorite: true,
  createdAt: DateTime(2026, 1, 10),
  updatedAt: DateTime(2026, 1, 10),
);

/// Sechs Rezepte wie in den Mockups, neueste zuerst.
final sampleRecipes = [
  samplePizza,
  _simple('gulasch', 'Gulasch mit Paprika', 'Morgen noch besser', 9),
  _simple(
    'bowl',
    'Halloumi-Bowl mit Couscous',
    'Frisch, mit Minze',
    8,
    diets: const {Diet.vegetarian},
  ),
  _simple(
    'spaghetti',
    'Spaghetti Bolognese',
    'Mit viel Parmesan',
    7,
    isFavorite: true,
  ),
  _simple(
    'asiatisch',
    'Gebratene Nudeln mit Tofu',
    'Aus dem Wok',
    6,
    diets: const {Diet.vegan, Diet.vegetarian},
  ),
  _simple('schnitzel', 'Schnitzel mit Kartoffelsalat', 'Mit Zitrone', 5),
];

Recipe _simple(
  String id,
  String title,
  String description,
  int day, {
  Set<Diet> diets = const {},
  bool isFavorite = false,
}) => Recipe(
  id: id,
  title: title,
  description: description,
  servings: 4,
  ingredients: const [
    Ingredient(name: 'Zwiebeln', rawAmount: '2', quantity: 2),
    Ingredient(name: 'Salz', rawAmount: 'etwas'),
  ],
  steps: const ['Zwiebeln schneiden.', 'Alles 20 Minuten kochen.'],
  diets: diets,
  cover: sampleImage(id),
  isFavorite: isFavorite,
  createdAt: DateTime(2026, 1, day),
  updatedAt: DateTime(2026, 1, day),
);

/// Ergebnis eines Imports mit zwei unsicheren Stellen.
const importedSpaetzle = ImportedRecipe(
  title: 'Käsespätzle',
  description: 'Von Oma, für kalte Tage',
  servings: 4,
  totalMinutes: 45,
  ingredients: [
    ImportedIngredient(
      ingredient: Ingredient(
        name: 'Mehl',
        rawAmount: '400 g',
        quantity: 400,
        unit: 'g',
      ),
    ),
    ImportedIngredient(
      ingredient: Ingredient(name: 'Eier', rawAmount: '5', quantity: 5),
      uncertain: true,
    ),
    ImportedIngredient(
      ingredient: Ingredient(
        name: 'Bergkäse',
        rawAmount: '250 g',
        quantity: 250,
        unit: 'g',
      ),
    ),
  ],
  steps: [
    ImportedStep(text: 'Mehl, Eier und Wasser zu einem zähen Teig schlagen.'),
    ImportedStep(
      text: 'Durch die Presse in kochendes Wasser drücken.',
      uncertain: true,
    ),
    ImportedStep(text: 'Mit dem Käse schichten und kurz überbacken.'),
  ],
  diets: {Diet.vegetarian},
);
