import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/recipes/domain/amount_parser.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/domain/servings_scaling.dart';

void main() {
  String scale(String raw, int? from, int? to, {String locale = 'de'}) {
    final (:quantity, :unit) = parseAmount(raw);
    return formatAmount(
      Ingredient(name: 'x', rawAmount: raw, quantity: quantity, unit: unit),
      from: from,
      to: to,
      locale: locale,
    );
  }

  group('unverändert', () {
    test('bei gleicher Portionszahl', () {
      expect(scale('1 1/2 Tassen', 4, 4), '1 1/2 Tassen');
      expect(scale('187 g', 4, 4), '187 g');
    });

    test('ohne Zahl', () {
      expect(scale('etwas', 2, 4), 'etwas');
      expect(scale('2-3 Zehen', 2, 4), '2-3 Zehen');
      expect(scale('', 2, 4), '');
    });

    test('ohne Portionen', () {
      expect(scale('200 g', null, 4), '200 g');
      expect(scale('200 g', 4, null), '200 g');
      expect(scale('200 g', 0, 4), '200 g');
      expect(scale('200 g', 4, 0), '200 g');
    });
  });

  const scaled = <(String, int, int), String>{
    // Ab 50 auf Fünfer.
    ('250 g', 4, 3): '190 g',
    ('125 g', 2, 4): '250 g',
    ('100 g', 3, 2): '65 g',
    ('50 g', 2, 6): '150 g',
    // Von 10 bis 50 ganze Zahlen.
    ('25 g', 4, 2): '13 g',
    ('10 g', 3, 4): '13 g',
    ('99 g', 2, 1): '50 g',
    // Unter 10 auf Viertel.
    ('3', 4, 2): '1½',
    ('1 TL', 4, 1): '¼ TL',
    ('3 TL', 4, 1): '¾ TL',
    ('5 EL', 4, 1): '1¼ EL',
    ('2 EL', 2, 4): '4 EL',
    ('1/3 Tasse', 4, 8): '¾ Tasse',
    // Große Einheiten genauer.
    ('1,2 kg', 4, 2): '0,6 kg',
    ('0,125 l', 4, 2): '0,06 l',
    ('1 kg', 4, 2): '½ kg',
    ('1,5 l', 2, 3): '2¼ l',
    // Winziges wird weder null noch ein Viertel.
    ('1 Prise', 10, 1): '0,1 Prise',
    ('1 g', 99, 1): '0,01 g',
    // Mehrzahl.
    ('1 Kugel', 2, 4): '2 Kugeln',
    ('1 Zehe', 2, 3): '1½ Zehen',
    ('2 Zehen', 2, 1): '1 Zehe',
    ('1 Dose (400 g)', 2, 4): '2 Dosen (400 g)',
    ('4 Scheiben', 4, 1): '1 Scheibe',
    ('2 x 400 g', 2, 4): '4 x 400 g',
  };
  for (final MapEntry(key: (raw, from, to), value: text) in scaled.entries) {
    test('$raw für $to statt $from: $text', () {
      expect(scale(raw, from, to), text);
    });
  }

  test('Dezimaltrenner nach Sprache', () {
    expect(scale('1.2 kg', 4, 2, locale: 'en'), '0.6 kg');
    expect(scale('1.2 kg', 4, 2, locale: 'en_US'), '0.6 kg');
    expect(scale('1 clove', 2, 4, locale: 'en'), '2 cloves');
  });
}
