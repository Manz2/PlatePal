import 'recipe.dart';

/// Einheiten mit eigener Mehrzahl.
const _plurals = {
  'Kugel': 'Kugeln',
  'Zehe': 'Zehen',
  'Dose': 'Dosen',
  'Scheibe': 'Scheiben',
  'Tasse': 'Tassen',
  'clove': 'cloves',
  'can': 'cans',
  'slice': 'slices',
  'cup': 'cups',
};
final _singulars = {
  for (final MapEntry(:key, :value) in _plurals.entries) value: key,
};

/// Bei großen Einheiten wäre ein Viertel zu grob (0,6 kg sind nicht ½ kg).
const _preciseUnits = {'kg', 'l', 'L', 'Liter', 'liter', 'Kilo'};

final _firstWord = RegExp(r'^\p{L}+', unicode: true);

/// Menge für [to] statt [from] Portionen, gerundet auf kochbare Werte.
///
/// Ohne Zahl, ohne Portionen oder bei gleicher Portionszahl bleibt der
/// Originaltext. [locale] bestimmt das Dezimaltrennzeichen.
String formatAmount(
  Ingredient ingredient, {
  int? from,
  int? to,
  required String locale,
}) {
  final quantity = ingredient.quantity;
  if (quantity == null ||
      from == null ||
      to == null ||
      from <= 0 ||
      to <= 0 ||
      from == to) {
    return ingredient.rawAmount;
  }

  final unit = ingredient.unit?.trim() ?? '';
  final word = _firstWord.stringMatch(unit) ?? '';
  final scaled = _round(
    quantity * to / from,
    precise: _preciseUnits.contains(word),
  );
  final number = _format(scaled, locale);
  if (unit.isEmpty) return number;
  final inflected = (scaled > 1 ? _plurals : _singulars)[word] ?? word;
  return '$number $inflected${unit.substring(word.length)}';
}

double _round(double value, {required bool precise}) {
  if (value >= 50) return (value / 5).round() * 5;
  if (value >= 10) return value.roundToDouble();
  // Winzige Mengen dürfen nicht zu null und nicht zu einem Viertel werden.
  if (value < 0.01) return 0.01;
  if (precise || value < 0.125) return (value * 100).round() / 100;
  return (value * 4).round() / 4;
}

String _format(double value, String locale) {
  final whole = value.truncate();
  final fraction = switch (value - whole) {
    0 => '',
    0.25 => '¼',
    0.5 => '½',
    0.75 => '¾',
    _ => null,
  };
  if (fraction != null) return whole == 0 ? fraction : '$whole$fraction';
  final text = '$value';
  return locale.startsWith('en') ? text : text.replaceFirst('.', ',');
}
