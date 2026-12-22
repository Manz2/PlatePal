import '../../../core/error/failure.dart';
import '../../recipes/domain/recipe.dart';
import '../domain/imported_recipe.dart';

/// Liest die Antwort von `recipeImport`. Einzelne unbrauchbare Werte fallen
/// weg oder werden gekürzt, damit der Editor sie speichern kann. Wirft
/// [FormatException] bei falschem Aufbau und [Failure], wenn nichts übrig ist.
ImportedRecipe readImportResponse(Object? data) {
  if (data is! Map) throw const FormatException('Antwort ist kein Objekt');
  final ingredients = _list(data, 'ingredients');
  final steps = _list(data, 'steps');

  final recipe = ImportedRecipe(
    title: _text(data['title'], max: Recipe.maxTitleLength),
    description: _text(data['description'], max: Recipe.maxDescriptionLength),
    servings: _int(data['servings'], max: Recipe.maxServings),
    totalMinutes: _int(data['totalMinutes']),
    ingredients: [
      for (final item in ingredients.take(Recipe.maxIngredients))
        ?_ingredient(item),
    ],
    steps: [for (final item in steps.take(Recipe.maxSteps)) ?_step(item)],
    diets: {
      for (final name in _list(data, 'diets')) ?Diet.values.asNameMap()[name],
    },
    sourceUrl: _sourceUrl(data['sourceUrl']),
  );
  if (recipe.title.isEmpty &&
      recipe.ingredients.isEmpty &&
      recipe.steps.isEmpty) {
    throw const Failure.recipeImport(ImportFailureReason.noRecipe);
  }
  return recipe;
}

ImportedIngredient? _ingredient(Object? item) {
  if (item is! Map) return null;
  final name = _text(item['name']);
  if (name.isEmpty) return null;
  final quantity = switch (item['quantity']) {
    final num value when value.isFinite && value > 0 => value.toDouble(),
    _ => null,
  };
  final unit = _text(item['unit']);
  final rawAmount = _text(item['rawAmount']);
  return ImportedIngredient(
    ingredient: Ingredient(
      name: name,
      rawAmount: rawAmount.isEmpty && quantity != null
          ? '${_plain(quantity)} $unit'.trim()
          : rawAmount,
      quantity: quantity,
      unit: unit.isEmpty ? null : unit,
    ),
    uncertain: item['uncertain'] == true,
  );
}

ImportedStep? _step(Object? item) {
  if (item is! Map) return null;
  final text = _text(item['text']);
  if (text.isEmpty) return null;
  return ImportedStep(text: text, uncertain: item['uncertain'] == true);
}

/// Fehlende Listen sind leer, alles andere als eine Liste ist ein Fehler.
List<Object?> _list(Map<Object?, Object?> data, String key) =>
    switch (data[key]) {
      null => const [],
      final List<Object?> list => list,
      _ => throw FormatException('$key ist keine Liste'),
    };

String _text(Object? value, {int? max}) {
  if (value is! String) return '';
  final text = value.trim();
  return max == null || text.length <= max ? text : text.substring(0, max);
}

int? _int(Object? value, {int? max}) => switch (value) {
  final num value
      when value.isFinite && value >= 1 && (max == null || value <= max) =>
    value.round(),
  _ => null,
};

String? _sourceUrl(Object? value) {
  final uri = value is String ? Uri.tryParse(value.trim()) : null;
  final isWeb = uri != null && uri.host.isNotEmpty && uri.scheme == 'https';
  return isWeb ? '$uri' : null;
}

String _plain(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';
