import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/recipes/domain/recipe_link.dart';

void main() {
  for (final (input, expected) in const [
    ('https://beispiel.de/pizza', 'https://beispiel.de/pizza'),
    ('  beispiel.de/pizza ', 'https://beispiel.de/pizza'),
    ('http://beispiel.de', 'http://beispiel.de'),
    ('HTTPS://Beispiel.de/A', 'https://beispiel.de/A'),
    ('beispiel.de:8443/a', 'https://beispiel.de:8443/a'),
    ('beispiel.de/?u=https://x.de', 'https://beispiel.de/?u=https://x.de'),
  ]) {
    test('"$input" ist eine Adresse', () {
      expect(parseWebLink(input).toString(), expected);
    });
  }

  for (final input in const [
    '',
    'pizza',
    'pizza mit käse.de',
    'ftp://beispiel.de',
    'javascript:alert(1)',
    'mailto:a@beispiel.de',
    'https://',
    'https://localhost/a',
  ]) {
    test('"$input" ist keine Adresse', () {
      expect(parseWebLink(input), isNull);
    });
  }

  test('ein Link, den die Regeln als zu lang ablehnen, gilt nicht', () {
    const start = 'https://beispiel.de/';
    final longest = start.padRight(maxLinkLength, 'a');
    expect(parseWebLink(longest), isNotNull);
    expect(parseWebLink('${longest}a'), isNull);
    // Umlaute werden beim Speichern länger.
    expect(parseWebLink('$start${'ä' * 400}'), isNull);
  });
}
