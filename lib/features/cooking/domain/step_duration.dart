const _fractions = {'½': 0.5, '¼': 0.25, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3};

const _number =
    r'(?:\d+\s+\d+/\d+|\d+/\d+|\d+\s?[½¼¾⅓⅔]|\d+(?:[.,]\d+)?|[½¼¾⅓⅔]|'
    r'half\s+an?|eine[rn]?\s+halben?|eine[rn]?|anderthalb|one|an?)';

/// Zahl oder Spanne mit Einheit, etwa „30 bis 40 Min.“ oder „1 1/2 Stunden“.
final _duration = RegExp(
  '(?<![\\p{L}\\d.,/])($_number)'
  '(?:\\s*(?:-|–|—|bis|to)\\s*$_number)?'
  r'(?:\s*|-)'
  '(?:(stunden?|std|hours?|hrs?|h)|(minuten?|min|minutes?|mins?)|'
  '(sekunden?|sek|seconds?|secs?))'
  r'(?![\p{L}\d])',
  caseSensitive: false,
  unicode: true,
);

/// Verbindet „1 Stunde“ und „30 Minuten“ zu einer Dauer.
final _joint = RegExp(r'^\.?,?\s*(?:und|and)?\s*$', caseSensitive: false);

/// „alle 5 Minuten“ sagt, wie oft, nicht wie lange.
final _repeated = RegExp(
  r'(?<!\p{L})(?:alle|every|each|jede)\s+$',
  caseSensitive: false,
  unicode: true,
);

/// Erste Dauer in einem Schritt; bei Spannen die untere Grenze. `null`, wenn
/// keine drinsteht oder sie für einen Timer zu lang ist.
Duration? parseStepDuration(String step) {
  final matches = _duration.allMatches(step).where((match) {
    final before = step.substring(0, match.start);
    return !_repeated.hasMatch(before);
  }).toList();
  for (final (index, match) in matches.indexed) {
    var total = _valueOf(match);
    var last = match;
    for (final next in matches.skip(index + 1)) {
      final joined = _joint.hasMatch(step.substring(last.end, next.start));
      if (!joined || _unitOf(next) >= _unitOf(last)) break;
      total += _valueOf(next);
      last = next;
    }
    if (total >= const Duration(seconds: 1) &&
        total <= const Duration(hours: 24)) {
      return total;
    }
  }
  return null;
}

/// Sekunden je Einheit.
int _unitOf(RegExpMatch match) => switch (match) {
  _ when match[2] != null => 3600,
  _ when match[3] != null => 60,
  _ => 1,
};

Duration _valueOf(RegExpMatch match) =>
    Duration(seconds: (_parseNumber(match[1]!) * _unitOf(match)).round());

double _parseNumber(String text) {
  final value = text.toLowerCase().trim();
  if (value == 'anderthalb') return 1.5;
  if (value.contains('hal')) return 0.5;
  if (RegExp('^[a-z]').hasMatch(value)) return 1;
  var total = 0.0;
  var rest = value;
  if (_fractions[value[value.length - 1]] case final fraction?) {
    total = fraction;
    rest = value.substring(0, value.length - 1).trim();
  }
  for (final part in rest.split(RegExp(r'\s+'))) {
    if (part.isEmpty) continue;
    final [numerator, ...denominator] = part.replaceAll(',', '.').split('/');
    final divisor = denominator.isEmpty ? 1.0 : double.parse(denominator.first);
    if (divisor > 0) total += double.parse(numerator) / divisor;
  }
  return total;
}
