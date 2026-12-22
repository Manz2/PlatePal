import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/features/today/domain/today_suggestion.dart';

void main() {
  final day = DateTime(2026, 1, 10);
  final ids = {for (var i = 0; i < 6; i++) 'r$i'};

  TodaySuggestion start(Random random, [Set<String>? recipeIds]) =>
      suggestToday(
        previous: null,
        day: day,
        recipeIds: recipeIds ?? ids,
        random: random,
      )!;

  test('ohne Rezepte gibt es keinen Vorschlag', () {
    expect(
      suggestToday(
        previous: null,
        day: day,
        recipeIds: const {},
        random: Random(1),
      ),
      isNull,
    );
  });

  test('bleibt am selben Tag gleich, auch wenn Rezepte dazukommen', () {
    final random = Random(1);
    final first = start(random);
    expect(
      suggestToday(
        previous: first,
        day: day,
        recipeIds: {...ids, 'neu'},
        random: random,
      ),
      first,
    );
  });

  test('ist das Rezept weg, kommt ein anderes', () {
    final random = Random(1);
    final first = start(random);
    final next = suggestToday(
      previous: first,
      day: day,
      recipeIds: ids.difference({first.current}),
      random: random,
    )!;
    expect(next.current, isNot(first.current));
    expect(next.day, day);
  });

  test('am nächsten Tag kommt etwas anderes', () {
    for (var seed = 0; seed < 50; seed++) {
      final random = Random(seed);
      final first = start(random);
      final tomorrow = day.add(const Duration(days: 1));
      final next = suggestToday(
        previous: first,
        day: tomorrow,
        recipeIds: ids,
        random: random,
      )!;
      expect(next.current, isNot(first.current));
      expect(next.shown, hasLength(1));
      expect(next.day, tomorrow);
    }
  });

  test('zeigt alle, bevor sich etwas wiederholt, nie zweimal direkt', () {
    for (var seed = 0; seed < 50; seed++) {
      final random = Random(seed);
      var suggestion = start(random);
      final seen = [suggestion.current];
      for (var i = 1; i < ids.length * 4; i++) {
        suggestion = suggestOther(suggestion, recipeIds: ids, random: random)!;
        expect(suggestion.current, isNot(seen.last));
        seen.add(suggestion.current);
      }
      for (var round = 0; round < 4; round++) {
        final start = round * ids.length;
        expect(seen.sublist(start, start + ids.length).toSet(), ids);
      }
    }
  });

  test('ein einziges Rezept bleibt der Vorschlag', () {
    final random = Random(1);
    final only = start(random, {'r0'});
    expect(
      suggestOther(only, recipeIds: {'r0'}, random: random)!.current,
      'r0',
    );
  });
}
