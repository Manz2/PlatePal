import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/images/stored_image.dart';
import '../../recipe_import/domain/imported_recipe.dart';
import 'amount_parser.dart';
import 'recipe.dart';
import 'recipe_link.dart';

part 'recipe_draft.freezed.dart';

/// Was einem Entwurf zum Speichern fehlt.
enum DraftIssue { title, ingredients, ingredientName, steps, link }

/// Zeile einer Zutat im Editor. [key] bleibt beim Verschieben gleich.
@freezed
abstract class IngredientDraft with _$IngredientDraft {
  const factory IngredientDraft({
    required int key,
    @Default('') String name,
    @Default('') String amount,

    /// Zutat, aus der die Zeile entstand. Solange der Mengentext gleich bleibt,
    /// gelten ihre erkannte Menge und Einheit weiter.
    Ingredient? source,

    /// Die KI konnte die Stelle nicht sicher lesen.
    @Default(false) bool uncertain,
  }) = _IngredientDraft;

  const IngredientDraft._();

  bool get isBlank => name.trim().isEmpty && amount.trim().isEmpty;

  /// Menge ohne Zutat.
  bool get lacksName => name.trim().isEmpty && amount.trim().isNotEmpty;

  Ingredient toIngredient() {
    final rawAmount = amount.trim();
    if (source case final source? when source.rawAmount.trim() == rawAmount) {
      return source.copyWith(name: name.trim(), rawAmount: rawAmount);
    }
    final parsed = parseAmount(rawAmount);
    return Ingredient(
      name: name.trim(),
      rawAmount: rawAmount,
      quantity: parsed.quantity,
      unit: parsed.unit,
    );
  }
}

/// Zeile eines Schritts im Editor. [key] bleibt beim Verschieben gleich.
@freezed
abstract class StepDraft with _$StepDraft {
  const factory StepDraft({
    required int key,
    @Default('') String text,
    @Default(false) bool uncertain,
  }) = _StepDraft;

  const StepDraft._();

  bool get isBlank => text.trim().isEmpty;
}

/// Ein Rezept, während es im Editor steht. Leere Zeilen sind erlaubt und
/// fallen beim Speichern weg.
@freezed
abstract class RecipeDraft with _$RecipeDraft {
  const factory RecipeDraft({
    @Default('') String title,
    @Default('') String description,
    int? servings,
    int? totalMinutes,
    @Default(<IngredientDraft>[]) List<IngredientDraft> ingredients,
    @Default(<StepDraft>[]) List<StepDraft> steps,
    @Default(<Diet>{}) Set<Diet> diets,
    StoredImage? cover,
    @Default(<StoredImage>[]) List<StoredImage> attachments,
    @Default('') String sourceUrl,

    /// Schlüssel der nächsten neuen Zeile.
    @Default(0) int nextKey,
  }) = _RecipeDraft;

  const RecipeDraft._();

  /// Leeres Rezept mit je einer leeren Zeile zum Ausfüllen.
  factory RecipeDraft.blank({String title = ''}) =>
      RecipeDraft(title: _cut(title.trim(), Recipe.maxTitleLength)).ready();

  factory RecipeDraft.fromRecipe(Recipe recipe) {
    final count = recipe.ingredients.length;
    return RecipeDraft(
      title: recipe.title,
      description: recipe.description,
      servings: recipe.servings,
      totalMinutes: recipe.totalMinutes,
      ingredients: [
        for (final (index, ingredient) in recipe.ingredients.indexed)
          IngredientDraft(
            key: index,
            name: ingredient.name,
            amount: ingredient.rawAmount,
            source: ingredient,
          ),
      ],
      steps: [
        for (final (index, step) in recipe.steps.indexed)
          StepDraft(key: count + index, text: step),
      ],
      diets: recipe.diets,
      cover: recipe.cover,
      attachments: recipe.attachments,
      sourceUrl: recipe.sourceUrl ?? '',
      nextKey: count + recipe.steps.length,
    ).ready();
  }

  factory RecipeDraft.fromImport(ImportedRecipe imported) {
    final ingredients = imported.ingredients.take(Recipe.maxIngredients);
    final steps = imported.steps.take(Recipe.maxSteps);
    final count = ingredients.length;
    return RecipeDraft(
      title: _cut(imported.title.trim(), Recipe.maxTitleLength),
      description: _cut(
        imported.description.trim(),
        Recipe.maxDescriptionLength,
      ),
      servings: imported.servings?.clamp(1, Recipe.maxServings),
      totalMinutes: imported.totalMinutes,
      ingredients: [
        for (final (index, row) in ingredients.indexed)
          IngredientDraft(
            key: index,
            name: row.ingredient.name,
            amount: row.ingredient.rawAmount,
            source: row.ingredient,
            uncertain: row.uncertain,
          ),
      ],
      steps: [
        for (final (index, step) in steps.indexed)
          StepDraft(
            key: count + index,
            text: step.text,
            uncertain: step.uncertain,
          ),
      ],
      diets: imported.diets,
      sourceUrl: imported.sourceUrl ?? '',
      nextKey: count + steps.length,
    ).ready();
  }

  /// Die KI war sich an mindestens einer Stelle unsicher.
  bool get hasUncertain =>
      ingredients.any((row) => row.uncertain) ||
      steps.any((row) => row.uncertain);

  /// Sorgt für mindestens eine Zeile je Liste.
  RecipeDraft ready() {
    var draft = this;
    if (draft.ingredients.isEmpty) draft = draft.addIngredient();
    if (draft.steps.isEmpty) draft = draft.addStep();
    return draft;
  }

  RecipeDraft addIngredient() => ingredients.length >= Recipe.maxIngredients
      ? this
      : copyWith(
          ingredients: [
            ...ingredients,
            IngredientDraft(key: nextKey),
          ],
          nextKey: nextKey + 1,
        );

  RecipeDraft addStep() => steps.length >= Recipe.maxSteps
      ? this
      : copyWith(
          steps: [
            ...steps,
            StepDraft(key: nextKey),
          ],
          nextKey: nextKey + 1,
        );

  /// Was gegenüber dem Stand [initial] beim Öffnen noch zu klären ist. Ein
  /// alter, nicht angefasster Link hält das Speichern nicht auf.
  Set<DraftIssue> issues({required RecipeDraft initial}) => {
    if (title.trim().isEmpty) DraftIssue.title,
    if (ingredients.every((row) => row.isBlank)) DraftIssue.ingredients,
    if (ingredients.any((row) => row.lacksName)) DraftIssue.ingredientName,
    if (steps.every((row) => row.isBlank)) DraftIssue.steps,
    if (sourceUrl.trim().isNotEmpty &&
        sourceUrl != initial.sourceUrl &&
        parseWebLink(sourceUrl) == null)
      DraftIssue.link,
  };

  /// Ob der Nutzer gegenüber [initial] etwas eingegeben oder geändert hat.
  /// Zusätzliche leere Zeilen zählen nicht.
  bool differsFrom(RecipeDraft initial) => _content != initial._content;

  /// Nur Eingaben, ohne Schlüssel, Markierungen und leere Zeilen.
  RecipeDraft get _content => copyWith(
    title: title.trim(),
    description: description.trim(),
    sourceUrl: sourceUrl.trim(),
    ingredients: [
      for (final row in ingredients)
        if (!row.isBlank)
          IngredientDraft(
            key: 0,
            name: row.name.trim(),
            amount: row.amount.trim(),
          ),
    ],
    steps: [
      for (final row in steps)
        if (!row.isBlank) StepDraft(key: 0, text: row.text.trim()),
    ],
    nextKey: 0,
  );

  /// Überträgt nur die Felder auf [base], die sich seit [initial] geändert
  /// haben. Alles andere behält exakt den alten Wert.
  Recipe applyTo(Recipe base, {required RecipeDraft initial}) {
    final now = _content;
    final then = initial._content;
    return base.copyWith(
      title: now.title == then.title ? base.title : now.title,
      description: now.description == then.description
          ? base.description
          : now.description,
      servings: servings == initial.servings ? base.servings : servings,
      totalMinutes: totalMinutes == initial.totalMinutes
          ? base.totalMinutes
          : totalMinutes,
      ingredients: _same(now.ingredients, then.ingredients)
          ? base.ingredients
          : [
              for (final row in ingredients)
                if (!row.isBlank) row.toIngredient(),
            ],
      steps: _same(now.steps, then.steps)
          ? base.steps
          : [for (final row in now.steps) row.text],
      diets: _same(diets, initial.diets) ? base.diets : diets,
      cover: cover == initial.cover ? base.cover : cover,
      attachments: _same(attachments, initial.attachments)
          ? base.attachments
          : attachments,
      sourceUrl: now.sourceUrl == then.sourceUrl
          ? base.sourceUrl
          : parseWebLink(now.sourceUrl)?.toString(),
    );
  }

  /// Neues Rezept aus dem Entwurf.
  Recipe toRecipe({required String id, required DateTime now}) => applyTo(
    Recipe(id: id, title: '', createdAt: now, updatedAt: now),
    initial: const RecipeDraft(),
  );

  static bool _same(Object a, Object b) =>
      const DeepCollectionEquality().equals(a, b);

  static String _cut(String text, int length) =>
      text.length <= length ? text : text.substring(0, length).trimRight();
}
