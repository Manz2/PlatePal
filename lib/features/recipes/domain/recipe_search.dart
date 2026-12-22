import 'package:freezed_annotation/freezed_annotation.dart';

import 'recipe.dart';

part 'recipe_search.freezed.dart';

/// Suche und Filter der Rezeptliste.
@freezed
abstract class RecipeFilter with _$RecipeFilter {
  const factory RecipeFilter({
    @Default('') String query,
    @Default(<Diet>{}) Set<Diet> diets,
  }) = _RecipeFilter;
}

/// Text in zwei Schreibweisen für den Vergleich: [plain] ohne Umlaute und
/// Akzente, [folded] zusätzlich mit ae = a, oe = o, ue = u. Beide zählen, sonst
/// fände „eis“ das „Kakaoeis“ nicht mehr.
class SearchText {
  factory SearchText(String text) {
    final plain = _plain(text);
    return SearchText._(plain, plain.replaceAllMapped(_digraph, (m) => m[1]!));
  }

  const SearchText._(this.plain, this.folded);

  static final _digraph = RegExp('([aou])e');

  final String plain;
  final String folded;

  bool contains(SearchText other) =>
      plain.contains(other.plain) || folded.contains(other.folded);
}

/// Ein Rezept mit vorbereitetem Suchtext, damit Tippen nichts neu berechnet.
class SearchableRecipe {
  SearchableRecipe(this.recipe, {this.isDeleted = false})
    : title = SearchText(recipe.title),
      details = SearchText(
        [
          recipe.description,
          for (final ingredient in recipe.ingredients) ingredient.name,
        ].join('\n'),
      );

  final Recipe recipe;

  /// Gelöscht, aber noch mit dem Angebot „Rückgängig“ an seiner Stelle.
  final bool isDeleted;
  final SearchText title;
  final SearchText details;
}

/// Neueste zuerst.
int compareByNewest(SearchableRecipe a, SearchableRecipe b) {
  final byDate = b.recipe.createdAt.compareTo(a.recipe.createdAt);
  return byDate != 0 ? byDate : b.recipe.id.compareTo(a.recipe.id);
}

/// Deutsche Wörterbuch-Reihenfolge: ä wie a, ß wie ss, ohne Groß und Klein.
int compareByTitle(SearchableRecipe a, SearchableRecipe b) {
  final byTitle = a.title.plain.compareTo(b.title.plain);
  return byTitle != 0 ? byTitle : compareByNewest(a, b);
}

/// Treffer in der Reihenfolge von [sorted], Titeltreffer zuerst. Alle Wörter
/// der Suche und alle gewählten Ernährungsweisen müssen passen. Gelöschte
/// Rezepte bleiben immer dabei, sonst wäre „Rückgängig“ unerreichbar.
List<SearchableRecipe> searchRecipes(
  List<SearchableRecipe> sorted,
  RecipeFilter filter,
) {
  final words = [
    for (final word in filter.query.split(RegExp(r'\s+')))
      if (word.isNotEmpty) SearchText(word),
  ];
  final inTitle = <SearchableRecipe>[];
  final elsewhere = <SearchableRecipe>[];
  for (final item in sorted) {
    if (words.every(item.title.contains)) {
      if (item.isDeleted || matchesDiets(item.recipe, filter.diets)) {
        inTitle.add(item);
      }
    } else if (item.isDeleted ||
        (matchesDiets(item.recipe, filter.diets) &&
            words.every(
              (word) =>
                  item.title.contains(word) || item.details.contains(word),
            ))) {
      elsewhere.add(item);
    }
  }
  return [...inTitle, ...elsewhere];
}

/// Vegane Rezepte sind auch vegetarisch.
bool matchesDiets(Recipe recipe, Set<Diet> wanted) => wanted.every(
  (diet) =>
      recipe.diets.contains(diet) ||
      (diet == Diet.vegetarian && recipe.diets.contains(Diet.vegan)),
);

String _plain(String text) {
  final buffer = StringBuffer();
  for (final rune in text.trim().toLowerCase().runes) {
    // Kombinierende Zeichen: „ä“ als a + ¨.
    if (rune >= 0x300 && rune <= 0x36F) continue;
    final char = String.fromCharCode(rune);
    buffer.write(_replacements[char] ?? char);
  }
  return buffer.toString();
}

final _replacements = {
  for (final (base, variants) in const [
    ('a', 'äàáâãå'),
    ('c', 'ç'),
    ('e', 'èéêë'),
    ('i', 'ìíîïı'),
    ('n', 'ñ'),
    ('o', 'öòóôõø'),
    ('s', 'ş'),
    ('u', 'üùúûů'),
    ('y', 'ýÿ'),
    ('ss', 'ß'),
    ('ae', 'æ'),
    ('oe', 'œ'),
  ])
    for (final variant in variants.split('')) variant: base,
};
