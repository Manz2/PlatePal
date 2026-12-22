import '../../recipes/domain/recipe.dart';

/// Stellen der Zutaten aus [ingredients], die in [step] vorkommen.
///
/// Verglichen werden ganze Wörter ohne Beugung („Tomate“ ↔ „Passierte
/// Tomaten“). Nennt der Schritt nur den Oberbegriff, zählt auch das Ende einer
/// Zusammensetzung („Öl“ ↔ „Olivenöl“), aber nie umgekehrt.
List<int> ingredientsInStep(String step, List<Ingredient> ingredients) {
  final words = _wordsOf(step).map(_formsOf).toList();
  final names = [
    for (final (index, ingredient) in ingredients.indexed)
      for (final name in _namesIn(ingredient.name)) (index: index, name: name),
  ];
  final found = <int>{};
  for (final word in words) {
    var hits = names.where((it) => _overlap(it.name.head, word)).toList();
    if (hits.isEmpty) {
      hits = names.where((it) => _endsWith(it.name.head, word)).toList();
    }
    // Mehrere „Öl“: Steht „Sesamöl“ oder „sesame oil“ da, zählt nur dieses.
    final exact = hits.where(
      (it) =>
          it.name.modifiers.isNotEmpty &&
          it.name.modifiers.every(
            (modifier) => words.any((word) => _overlap(modifier, word)),
          ),
    );
    found.addAll((exact.isEmpty ? hits : exact).map((it) => it.index));
  }
  return found.toList()..sort();
}

/// Name einer Zutat: das tragende Hauptwort und seine Beiwörter.
typedef _Name = ({Set<String> head, List<Set<String>> modifiers});

final _word = RegExp(r'\p{L}+', unicode: true);
final _details = RegExp(r'\([^)]*\)|,.*$|\s[-–]\s.*$');
final _alternatives = RegExp(
  r'\s+(?:und|oder|and|or)\s+|\s*[/&+]\s*',
  caseSensitive: false,
);

/// Ab hier folgt nur noch der Zweck („zum Braten“, „for frying“).
final _purpose = RegExp(
  r'\s(?:zum|zur|für|aus|in|im|mit|nach|ohne|for|to|with|from|without)\s.*$',
  caseSensitive: false,
);

/// Nachgestellte Eigenschaften („Tomaten gehackt“, „parsley chopped“).
final _descriptor = RegExp(
  r'^(?:ge\p{Ll}+(?:t|en)|zer\p{Ll}+|frisch|fein|grob|warm|kalt|weich|optional|'
  r'bio|chopped|diced|fresh|ground|sliced|minced|grated|melted|softened|'
  r'finely|roughly)$',
  unicode: true,
);

Iterable<String> _wordsOf(String text) =>
    _word.allMatches(text).map((match) => match[0]!);

Iterable<_Name> _namesIn(String ingredient) sync* {
  final name = ingredient
      .replaceAll(_details, '')
      .replaceFirst(_purpose, '')
      .trim();
  for (final part in name.split(_alternatives)) {
    final words = _wordsOf(part).toList();
    while (words.length > 1 && _descriptor.hasMatch(words.last)) {
      words.removeLast();
    }
    if (words.isEmpty) continue;
    yield (
      head: _formsOf(words.removeLast()),
      modifiers: words.map(_formsOf).toList(),
    );
  }
}

const _endings = ['ern', 'en', 'er', 'es', 'e', 'n', 's'];

/// Das Wort und seine möglichen Grundformen, klein und ohne Umlaute.
Set<String> _formsOf(String word) {
  final plain = word
      .toLowerCase()
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');
  return {
    plain,
    // Einzige gängige Zutat mit zwei Buchstaben und Mehrzahl.
    if (plain == 'eier' || plain == 'eiern') 'ei',
    if (plain.endsWith('ies') && plain.length > 4)
      '${plain.substring(0, plain.length - 3)}y',
    for (final ending in _endings)
      if (plain.endsWith(ending) && plain.length - ending.length >= 3)
        plain.substring(0, plain.length - ending.length),
  };
}

bool _overlap(Set<String> a, Set<String> b) => a.any(b.contains);

/// Ob [compound] eine Zusammensetzung mit [word] als Grundwort ist.
bool _endsWith(Set<String> compound, Set<String> word) => compound.any(
  (long) => word.any(
    (short) =>
        (short.length >= 4 || short == 'ol') &&
        long.length - short.length >= 3 &&
        long.endsWith(short) &&
        // „Schwein“ ist kein Wein.
        long != 'sch$short',
  ),
);
