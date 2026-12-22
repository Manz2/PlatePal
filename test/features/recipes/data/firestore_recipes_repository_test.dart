import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/stored_image.dart';
import 'package:platepal/features/recipes/data/firestore_recipes_repository.dart';
import 'package:platepal/features/recipes/data/recipe_mapper.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/recording_logger.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late RecordingLogger logger;
  late FirestoreRecipesRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    logger = RecordingLogger();
    repository = FirestoreRecipesRepository(firestore, 'a', logger: logger);
  });

  DocumentReference<Map<String, dynamic>> doc(String id) =>
      firestore.doc('users/a/recipes/$id');
  Future<Map<String, dynamic>> data(String id) async =>
      (await doc(id).get()).data()!;

  test('schreibt genau die Felder des Datenmodells', () async {
    await repository.create(samplePizza);
    final written = await data('pizza');
    expect(written.keys, {
      'title',
      'description',
      'servings',
      'totalMinutes',
      'ingredients',
      'steps',
      'diets',
      'cover',
      'attachments',
      'isFavorite',
      'sourceUrl',
      'createdAt',
      'updatedAt',
      'schemaVersion',
    });
    expect(written['schemaVersion'], 1);
    expect(written['createdAt'], Timestamp.fromDate(samplePizza.createdAt));
    expect(written['updatedAt'], isNot(written['createdAt']));
    expect(written['diets'], ['vegetarian']);
    expect(written['cover'], {'path': 'pizza.jpg', 'thumbPath': 'pizza.jpg'});
    expect((written['ingredients'] as List).last, {
      'name': 'Salz',
      'quantity': null,
      'unit': null,
      'rawAmount': 'etwas',
    });
    expect(written, containsPair('sourceUrl', null));
  });

  test('updatedAt ist immer der Zeitstempel des Servers', () {
    expect(writeRecipe(samplePizza)['updatedAt'], FieldValue.serverTimestamp());
  });

  test('liest, was es schreibt', () async {
    await repository.create(samplePizza);
    final read = (await repository.watchAll().first).single;
    expect(read.copyWith(updatedAt: samplePizza.updatedAt), samplePizza);
  });

  test('neueste zuerst', () async {
    for (final recipe in sampleRecipes.reversed) {
      await repository.create(recipe);
    }
    final all = await repository.watchAll().first;
    expect(all.map((it) => it.id), sampleRecipes.map((it) => it.id));
  });

  test('wiederhergestellt behält ein Rezept Platz und ID', () async {
    await repository.create(samplePizza);
    await repository.delete('pizza');
    expect(await repository.watchAll().first, isEmpty);
    await repository.create(samplePizza);
    final restored = (await repository.watchAll().first).single;
    expect(restored.id, 'pizza');
    expect(restored.createdAt, samplePizza.createdAt);
  });

  test('defekte Dokumente fehlen und werden einmal gemeldet', () async {
    await doc('kaputt').set({'title': 42, 'createdAt': Timestamp.now()});
    await doc('ohne-datum').set({'title': 'x'});
    await repository.create(samplePizza);
    final lists = StreamIterator(repository.watchAll());
    expect(await lists.moveNext(), isTrue);
    expect(lists.current.map((it) => it.id), ['pizza']);
    await repository.setFavorite('pizza', isFavorite: false);
    expect(await lists.moveNext(), isTrue);
    expect(lists.current.single.isFavorite, isFalse);
    expect(logger.errors, hasLength(2));
    await lists.cancel();
  });

  group('update', () {
    test('schreibt nur geänderte Felder', () async {
      await repository.create(samplePizza);
      // Ein anderes Gerät ändert gleichzeitig den Favoriten.
      await doc('pizza').update({'isFavorite': false});
      await repository.update(
        before: samplePizza,
        after: samplePizza.copyWith(title: 'Pizza Bianca'),
      );
      final written = await data('pizza');
      expect(written['title'], 'Pizza Bianca');
      expect(written['isFavorite'], isFalse);
    });

    test('ohne Änderung wird nichts geschrieben', () async {
      // Das Dokument fehlt: Ein Schreibversuch würde scheitern.
      await repository.update(
        before: samplePizza,
        after: samplePizza.copyWith(
          steps: [...samplePizza.steps],
          diets: {...samplePizza.diets},
        ),
      );
    });

    test('legt ein anderswo gelöschtes Rezept nicht wieder an', () async {
      await expectLater(
        repository.update(
          before: samplePizza,
          after: samplePizza.copyWith(title: 'x'),
        ),
        throwsA(const Failure.notFound()),
      );
    });
  });

  test('jedes geänderte Feld kommt an, geleerte als null', () {
    Map<String, Object?> changes(Recipe after) =>
        writeRecipeChanges(samplePizza, after);
    expect(changes(samplePizza.copyWith(servings: null)), {'servings': null});
    expect(changes(samplePizza.copyWith(cover: null)), {'cover': null});
    expect(changes(samplePizza.copyWith(diets: {Diet.vegan})), {
      'diets': ['vegan'],
    });
    expect(
      changes(
        samplePizza.copyWith(
          attachments: const [StoredImage(path: 'p', thumbPath: 't')],
        ),
      ),
      {
        'attachments': [
          {'path': 'p', 'thumbPath': 't'},
        ],
      },
    );
    expect(
      changes(samplePizza.copyWith(ingredients: const [Ingredient(name: 'x')])),
      {
        'ingredients': [
          {'name': 'x', 'quantity': null, 'unit': null, 'rawAmount': ''},
        ],
      },
    );
  });

  group('readRecipe', () {
    final minimal = {'title': 'Suppe', 'createdAt': Timestamp(100, 0)};

    test('ausstehender Zeitstempel des Servers ist lokal null', () {
      final recipe = readRecipe('x', {
        ...minimal,
        'updatedAt': null,
      }, hasPendingWrites: true);
      expect(recipe.updatedAt, recipe.createdAt);
      expect(recipe.hasPendingWrites, isTrue);
    });

    test('ganze Zahlen und unbekannte Ernährungsweisen', () {
      final recipe = readRecipe('x', {
        ...minimal,
        'servings': 2.0,
        'diets': ['vegan', 'paleo'],
        'ingredients': [
          {'name': 'Mehl', 'quantity': 250, 'unit': 'g', 'rawAmount': '250 g'},
        ],
      });
      expect(recipe.servings, 2);
      expect(recipe.diets, {Diet.vegan});
      expect(recipe.ingredients.single.quantity, 250.0);
    });
  });

  test('Konten sehen nur ihre Rezepte', () async {
    await repository.create(samplePizza);
    final other = FirestoreRecipesRepository(firestore, 'b', logger: logger);
    expect(await other.watchAll().first, isEmpty);
  });

  test('neue IDs sind eindeutig', () {
    expect(repository.newId(), isNot(repository.newId()));
  });
}
