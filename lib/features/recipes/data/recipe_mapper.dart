import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/firebase/firestore_converter.dart';
import '../../../core/images/stored_image.dart';
import '../domain/recipe.dart';

const _schemaVersion = 1;

/// Liest ein Rezept (docs/architecture/03-data-model.md). Wirft, wenn ein
/// Pflichtfeld fehlt oder den falschen Typ hat.
Recipe readRecipe(
  String id,
  Map<String, dynamic> data, {
  bool hasPendingWrites = false,
}) {
  final createdAt = readTimestamp(data['createdAt']);
  if (createdAt == null) throw const FormatException('createdAt fehlt');
  return Recipe(
    id: id,
    title: data['title'] as String,
    description: data['description'] as String? ?? '',
    servings: (data['servings'] as num?)?.toInt(),
    totalMinutes: (data['totalMinutes'] as num?)?.toInt(),
    ingredients: [
      for (final item in data['ingredients'] as List? ?? const [])
        _readIngredient(item as Map),
    ],
    steps: [
      for (final step in data['steps'] as List? ?? const []) step as String,
    ],
    diets: {
      for (final name in data['diets'] as List? ?? const [])
        ?Diet.values.asNameMap()[name],
    },
    cover: switch (data['cover']) {
      final Map<Object?, Object?> cover => _readImage(cover),
      _ => null,
    },
    attachments: [
      for (final image in data['attachments'] as List? ?? const [])
        _readImage(image as Map),
    ],
    isFavorite: data['isFavorite'] as bool? ?? false,
    sourceUrl: data['sourceUrl'] as String?,
    createdAt: createdAt,
    // Bis der Server antwortet, ist sein Zeitstempel lokal `null`.
    updatedAt: readTimestamp(data['updatedAt']) ?? createdAt,
    hasPendingWrites: hasPendingWrites,
  );
}

/// Alle Felder eines Rezepts, auch leere.
Map<String, Object?> writeRecipe(Recipe recipe) => {
  for (final field in _fields) field.name: field.write(recipe),
  'createdAt': Timestamp.fromDate(recipe.createdAt),
  'updatedAt': FieldValue.serverTimestamp(),
  'schemaVersion': _schemaVersion,
};

/// Nur die Felder, in denen sich [after] von [before] unterscheidet, damit
/// zwei Geräte sich nicht gegenseitig überschreiben. Ohne `updatedAt`.
Map<String, Object?> writeRecipeChanges(Recipe before, Recipe after) => {
  for (final field in _fields)
    if (!field.isSame(before, after)) field.name: field.write(after),
};

final _fields = <_Field>[
  _Field('title', (it) => it.title),
  _Field('description', (it) => it.description),
  _Field('servings', (it) => it.servings),
  _Field('totalMinutes', (it) => it.totalMinutes),
  _Field(
    'ingredients',
    (it) => it.ingredients,
    write: (it) => it.ingredients.map(_writeIngredient).toList(),
  ),
  _Field('steps', (it) => it.steps),
  _Field(
    'diets',
    (it) => it.diets,
    write: (it) => [
      for (final diet in Diet.values)
        if (it.diets.contains(diet)) diet.name,
    ],
  ),
  _Field(
    'cover',
    (it) => it.cover,
    write: (it) => switch (it.cover) {
      final cover? => _writeImage(cover),
      null => null,
    },
  ),
  _Field(
    'attachments',
    (it) => it.attachments,
    write: (it) => it.attachments.map(_writeImage).toList(),
  ),
  _Field('isFavorite', (it) => it.isFavorite),
  _Field('sourceUrl', (it) => it.sourceUrl),
];

/// Ein Feld im Dokument: [_value] zum Vergleichen, [write] fürs Schreiben.
class _Field {
  _Field(this.name, this._value, {Object? Function(Recipe recipe)? write})
    : write = write ?? _value;

  final String name;
  final Object? Function(Recipe recipe) _value;
  final Object? Function(Recipe recipe) write;

  bool isSame(Recipe a, Recipe b) => switch ((_value(a), _value(b))) {
    (final List<Object?> a, final List<Object?> b) => listEquals(a, b),
    (final Set<Object?> a, final Set<Object?> b) => setEquals(a, b),
    (final a, final b) => a == b,
  };
}

Ingredient _readIngredient(Map<Object?, Object?> data) => Ingredient(
  name: data['name'] as String,
  rawAmount: data['rawAmount'] as String? ?? '',
  quantity: (data['quantity'] as num?)?.toDouble(),
  unit: data['unit'] as String?,
);

Map<String, Object?> _writeIngredient(Ingredient ingredient) => {
  'name': ingredient.name,
  'quantity': ingredient.quantity,
  'unit': ingredient.unit,
  'rawAmount': ingredient.rawAmount,
};

StoredImage _readImage(Map<Object?, Object?> data) => StoredImage(
  path: data['path'] as String,
  thumbPath: data['thumbPath'] as String,
);

Map<String, Object?> _writeImage(StoredImage image) => {
  'path': image.path,
  'thumbPath': image.thumbPath,
};
