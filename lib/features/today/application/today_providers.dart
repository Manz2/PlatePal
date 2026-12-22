import 'dart:async';
import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/settings/device_settings.dart';
import '../../../core/time/clock_provider.dart';
import '../../recipes/application/recipe_providers.dart';
import '../../recipes/domain/recipe.dart';
import '../domain/today_suggestion.dart';

part 'today_providers.g.dart';

/// Zufall für den Vorschlag; in Tests mit festem Startwert.
@Riverpod(keepAlive: true)
Random todayRandom(Ref ref) => Random();

/// Das vorgeschlagene Rezept; `null` ohne Rezepte.
///
/// Der Stand liegt auf dem Gerät, damit der Vorschlag auch nach einem Neustart
/// der App den Tag über bleibt.
@riverpod
class TodayRecipe extends _$TodayRecipe {
  @override
  AsyncValue<Recipe?> build() => ref.watch(recipesProvider).whenData((all) {
    final suggestion = suggestToday(
      previous: _load(),
      day: _today(),
      recipeIds: _ids(all),
      random: ref.watch(todayRandomProvider),
    );
    return _show(suggestion, all);
  });

  /// „Was anderes“.
  void next() {
    final all = ref.read(recipesProvider).value;
    final previous = _load();
    if (all == null || previous == null) return;
    state = AsyncData(
      _show(
        suggestOther(
          previous,
          recipeIds: _ids(all),
          random: ref.read(todayRandomProvider),
        ),
        all,
      ),
    );
  }

  /// Nach dem Zurückkehren in die App kann ein neuer Tag sein.
  void refresh() {
    if (_load()?.day != _today()) ref.invalidateSelf();
  }

  Set<String> _ids(List<Recipe> all) => {for (final recipe in all) recipe.id};

  DateTime _today() {
    final now = ref.read(clockProvider).now();
    return DateTime(now.year, now.month, now.day);
  }

  Recipe? _show(TodaySuggestion? suggestion, List<Recipe> all) {
    if (suggestion == null) return null;
    unawaited(
      ref.read(sharedPreferencesProvider).setStringList(
        DeviceSettingsKeys.todaySuggestion,
        [suggestion.day.toIso8601String(), ...suggestion.shown],
      ),
    );
    return all.firstWhere((recipe) => recipe.id == suggestion.current);
  }

  TodaySuggestion? _load() {
    final values = ref
        .read(sharedPreferencesProvider)
        .getStringList(DeviceSettingsKeys.todaySuggestion);
    if (values == null || values.length < 2) return null;
    final day = DateTime.tryParse(values.first);
    if (day == null) return null;
    return TodaySuggestion(day: day, shown: values.sublist(1));
  }
}
