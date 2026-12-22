import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/recipes/domain/amount_parser.dart';

void main() {
  const readable = <String, (double, String?)>{
    '200 g': (200, 'g'),
    '200g': (200, 'g'),
    '  2   EL ': (2, 'EL'),
    '2': (2, null),
    '1,5 l': (1.5, 'l'),
    '1.5 l': (1.5, 'l'),
    '0,125 l': (0.125, 'l'),
    '1/2 TL': (0.5, 'TL'),
    '3 / 4 Tasse': (0.75, 'Tasse'),
    '1⁄2 TL': (0.5, 'TL'),
    '1 1/2 Tassen': (1.5, 'Tassen'),
    '½ Bund': (0.5, 'Bund'),
    '1½ Zwiebeln': (1.5, 'Zwiebeln'),
    '1 ½': (1.5, null),
    '⅛ l': (0.125, 'l'),
    '⅓ Tasse': (1 / 3, 'Tasse'),
    '2 2/3': (8 / 3, null),
    '250\u00a0ml': (250, 'ml'),
    '2 x 400 g': (2, 'x 400 g'),
    '1 Dose (400-500 g)': (1, 'Dose (400-500 g)'),
    '2 große': (2, 'große'),
    '1 Hand voll': (1, 'Hand voll'),
  };
  for (final MapEntry(key: raw, value: (quantity, unit)) in readable.entries) {
    test('„$raw“', () {
      final amount = parseAmount(raw);
      expect(amount.quantity, closeTo(quantity, 1e-9));
      expect(amount.unit, unit);
    });
  }

  const unreadable = [
    '',
    ' ',
    'etwas',
    'ca. 200 g',
    'g',
    '2-3',
    '2 - 3 EL',
    '2–3 Zehen',
    '½-1 TL',
    '1/2-1 TL',
    '1-½',
    '2 bis 3 Zehen',
    '2 oder 3',
    '2 to 3 cups',
    '200 g bis 250 g',
    '1 EL + 1 TL',
    '1 EL und 1 TL',
    '1.000 g',
    '1,000 g',
    '1 000 g',
    '1/0',
    '0',
    '0 g',
    '-5 g',
    '1. Wahl',
    '1/2/3',
    '1234567890 g',
    '1,2345 g',
  ];
  for (final raw in unreadable) {
    test('„$raw“ ist nicht rechenbar', () {
      expect(parseAmount(raw), (quantity: null, unit: null));
    });
  }
}
