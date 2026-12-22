const _fractions = {
  '¼': 1 / 4,
  '½': 1 / 2,
  '¾': 3 / 4,
  '⅓': 1 / 3,
  '⅔': 2 / 3,
  '⅕': 1 / 5,
  '⅖': 2 / 5,
  '⅗': 3 / 5,
  '⅘': 4 / 5,
  '⅙': 1 / 6,
  '⅚': 5 / 6,
  '⅛': 1 / 8,
  '⅜': 3 / 8,
  '⅝': 5 / 8,
  '⅞': 7 / 8,
};

final _unicodeFraction = _fractions.keys.join();

/// „1 1/2“, „1½“, „1/2“, „½“, „1,5“ oder „200“, danach der Rest.
final _amount = RegExp(
  '^(?:'
  r'(?:(?<whole>\d{1,3})\s+)?(?<numerator>\d{1,3})\s?[/⁄]\s?(?<denominator>\d{1,3})'
  '|'
  '(?<mixed>\\d{1,3})?\\s*(?<unicode>[$_unicodeFraction])'
  '|'
  r'(?<number>\d{1,6})(?:[.,](?<decimals>\d{1,3}))?'
  r')(?<rest>.*)$',
  dotAll: true,
);

/// Zeichen, nach denen die Zahl kein fertiger Wert ist („2-3“, „1 000“).
final _unfinished = RegExp('^[\\d.,/⁄\\-–—~+$_unicodeFraction]');

/// Eine zweite Menge außerhalb von Klammern („2 bis 3“, „1 EL + 1 TL“).
final _secondAmount = RegExp(
  r'(?:[-–—+&/]|(?<!\p{L})(?:bis|oder|und|plus|to|or|and))\s*'
  '[\\d$_unicodeFraction]',
  unicode: true,
  caseSensitive: false,
);
final _parentheses = RegExp(r'\([^)]*\)');

/// Liest Zahl und Einheit aus dem Originaltext einer Menge.
///
/// Beides ist `null`, wenn sich mit dem Text nicht sicher rechnen lässt:
/// Bereiche („2-3“), Angaben wie „ca. 200 g“ oder „etwas“ und mehrdeutige
/// Tausender („1.000 g“).
({double? quantity, String? unit}) parseAmount(String raw) {
  const unknown = (quantity: null, unit: null);
  final match = _amount.firstMatch(raw.trim());
  if (match == null) return unknown;

  final rest = match.namedGroup('rest')!.trim();
  if (_unfinished.hasMatch(rest) ||
      _secondAmount.hasMatch(rest.replaceAll(_parentheses, ''))) {
    return unknown;
  }

  final quantity = _quantity(match);
  if (quantity == null || quantity <= 0) return unknown;
  return (quantity: quantity, unit: rest.isEmpty ? null : rest);
}

double? _quantity(RegExpMatch match) {
  if (match.namedGroup('unicode') case final fraction?) {
    return _int(match, 'mixed') + _fractions[fraction]!;
  }
  if (match.namedGroup('denominator') != null) {
    final denominator = _int(match, 'denominator');
    if (denominator == 0) return null;
    return _int(match, 'whole') + _int(match, 'numerator') / denominator;
  }
  final whole = _int(match, 'number');
  final decimals = match.namedGroup('decimals');
  if (decimals == null) return whole.toDouble();
  // „1.000“ kann eins oder tausend heißen, „0,125“ dagegen nur ein Achtel.
  if (decimals.length == 3 && whole != 0) return null;
  return double.parse('$whole.$decimals');
}

int _int(RegExpMatch match, String group) =>
    int.parse(match.namedGroup(group) ?? '0');
