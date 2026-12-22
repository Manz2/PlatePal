import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/cooking/domain/step_duration.dart';

void main() {
  const minute = Duration(minutes: 1);
  final cases = <String, Duration?>{
    'Die Pizza 10 Minuten backen.': minute * 10,
    '1 Stunde ruhen lassen': minute * 60,
    'Teig 1 1/2 Stunden gehen lassen': minute * 90,
    'Teig 1½ Stunden gehen lassen': minute * 90,
    'Etwa 1,5 Std. schmoren': minute * 90,
    '½ Stunde kühlen': minute * 30,
    '3/4 Stunde kühlen': minute * 45,
    '30-40 Min. backen': minute * 30,
    '30 – 40 Minuten backen': minute * 30,
    '30 bis 40 Minuten backen': minute * 30,
    '1 bis 1 1/2 Stunden garen': minute * 60,
    '30 Sekunden bis 1 Minute rösten': const Duration(seconds: 30),
    '1 Stunde 30 Minuten garen': minute * 90,
    '1 Stunde und 15 Minuten garen': minute * 75,
    '1 h 5 min garen': minute * 65,
    '10min kochen': minute * 10,
    'Eine Minute rühren': minute,
    'Eine halbe Stunde ruhen lassen': minute * 30,
    'nach einer halben Stunde wenden': minute * 30,
    'anderthalb Stunden schmoren': minute * 90,
    'Stir for 45 seconds': const Duration(seconds: 45),
    'Bake for 1 hour': minute * 60,
    'Rest for half an hour': minute * 30,
    'Simmer for an hour': minute * 60,
    'Bake 25 to 30 minutes': minute * 25,
    'Let it do a 10-minute rest': minute * 10,
    'Alle 5 Minuten umrühren, insgesamt 30 Minuten garen': minute * 30,
    '5 Minuten anbraten, dann 20 Minuten köcheln': minute * 5,
    'Den Ofen auf 250 Grad vorheizen.': null,
    '2 Handvoll Spinat, 3 Stunts': null,
    'Über Nacht ziehen lassen': null,
    'Minutensteak braten': null,
    '48 Stunden reifen lassen': null,
    '0 Minuten warten': null,
    '1/0 Stunden': null,
    '': null,
  };
  for (final MapEntry(key: step, value: expected) in cases.entries) {
    test('„$step“ → $expected', () {
      expect(parseStepDuration(step), expected);
    });
  }
}
