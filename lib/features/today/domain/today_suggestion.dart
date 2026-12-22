import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'today_suggestion.freezed.dart';

/// Vorschlag des Tages. [shown] sind die Rezept-IDs, die in dieser Runde schon
/// dran waren; die letzte ist der aktuelle Vorschlag.
@freezed
abstract class TodaySuggestion with _$TodaySuggestion {
  const factory TodaySuggestion({
    required DateTime day,
    required List<String> shown,
  }) = _TodaySuggestion;

  const TodaySuggestion._();

  String get current => shown.last;
}

/// Vorschlag für [day]: Er bleibt den Tag über gleich, solange es das Rezept
/// gibt. `null` ohne Rezepte.
TodaySuggestion? suggestToday({
  required TodaySuggestion? previous,
  required DateTime day,
  required Set<String> recipeIds,
  required Random random,
}) {
  if (previous == null || previous.day != day) {
    return _next(
      TodaySuggestion(day: day, shown: const []),
      // Nicht zwei Tage hintereinander dasselbe.
      avoid: previous?.current,
      recipeIds: recipeIds,
      random: random,
    );
  }
  if (recipeIds.contains(previous.current)) return previous;
  return suggestOther(previous, recipeIds: recipeIds, random: random);
}

/// Der nächste Vorschlag. Alle Rezepte kommen dran, bevor sich eins
/// wiederholt, und nie dasselbe zweimal direkt nacheinander.
TodaySuggestion? suggestOther(
  TodaySuggestion previous, {
  required Set<String> recipeIds,
  required Random random,
}) => _next(
  previous,
  avoid: previous.current,
  recipeIds: recipeIds,
  random: random,
);

TodaySuggestion? _next(
  TodaySuggestion previous, {
  required String? avoid,
  required Set<String> recipeIds,
  required Random random,
}) {
  if (recipeIds.isEmpty) return null;
  final candidates = recipeIds.difference({...previous.shown, avoid});
  if (candidates.isNotEmpty) {
    final pick = candidates.elementAt(random.nextInt(candidates.length));
    return previous.copyWith(shown: [...previous.shown, pick]);
  }
  // Runde vorbei: neu mischen, nur nicht mit dem letzten beginnen.
  final others = recipeIds.difference({avoid});
  final pool = others.isEmpty ? recipeIds : others;
  return previous.copyWith(
    shown: [pool.elementAt(random.nextInt(pool.length))],
  );
}
