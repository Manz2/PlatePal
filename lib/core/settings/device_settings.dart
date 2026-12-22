import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'device_settings.freezed.dart';
part 'device_settings.g.dart';

/// Hell, dunkel oder wie das Handy.
enum Appearance { system, light, dark }

/// Sprache der App; [system] folgt dem Handy.
enum AppLanguage { system, de, en }

/// Reihenfolge der Rezeptliste.
enum RecipeSort { newest, title }

/// Gerätebezogene Einstellungen (nicht nutzerbezogen, nicht in Firestore).
@freezed
abstract class DeviceSettings with _$DeviceSettings {
  const factory DeviceSettings({
    @Default(Appearance.system) Appearance appearance,
    @Default(AppLanguage.system) AppLanguage language,
    @Default(DeviceSettings.defaultFontSize) double recipeFontSize,
    @Default(RecipeSort.newest) RecipeSort recipeSort,
  }) = _DeviceSettings;

  const DeviceSettings._();

  static const double minFontSize = 18;
  static const double maxFontSize = 30;
  static const double defaultFontSize = 22;

  /// Faktor für den Rezepttext auf Detailseite und im Kochmodus.
  double get recipeTextScale => recipeFontSize / defaultFontSize;
}

/// Schlüssel in den SharedPreferences.
abstract final class DeviceSettingsKeys {
  static const appearance = 'device.appearance';
  static const language = 'device.language';
  static const recipeFontSize = 'device.recipe_font_size';
  static const recipeSort = 'device.recipe_sort';
  static const todaySuggestion = 'device.today_suggestion';
  static const authRegisteredUids = 'device.auth_registered_uids';
  static const authPromptedUids = 'device.auth_prompted_uids';

  static const all = {
    appearance,
    language,
    recipeFontSize,
    recipeSort,
    todaySuggestion,
    authRegisteredUids,
    authPromptedUids,
  };
}

/// Wird in `bootstrap()` erzeugt und per Override bereitgestellt, weil das
/// Laden asynchron ist und die Einstellungen ab dem ersten Frame gelten.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw UnimplementedError('sharedPreferencesProvider in bootstrap() setzen');

Future<SharedPreferencesWithCache> createSharedPreferences() =>
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: DeviceSettingsKeys.all,
      ),
    );

@Riverpod(keepAlive: true)
class DeviceSettingsNotifier extends _$DeviceSettingsNotifier {
  @override
  DeviceSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DeviceSettings(
      appearance: _enumByName(
        Appearance.values,
        prefs.getString(DeviceSettingsKeys.appearance),
        Appearance.system,
      ),
      language: _enumByName(
        AppLanguage.values,
        prefs.getString(DeviceSettingsKeys.language),
        AppLanguage.system,
      ),
      recipeFontSize:
          (prefs.getDouble(DeviceSettingsKeys.recipeFontSize) ??
                  DeviceSettings.defaultFontSize)
              .clamp(DeviceSettings.minFontSize, DeviceSettings.maxFontSize),
      recipeSort: _enumByName(
        RecipeSort.values,
        prefs.getString(DeviceSettingsKeys.recipeSort),
        RecipeSort.newest,
      ),
    );
  }

  SharedPreferencesWithCache get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> setAppearance(Appearance value) async {
    state = state.copyWith(appearance: value);
    await _prefs.setString(DeviceSettingsKeys.appearance, value.name);
  }

  Future<void> setLanguage(AppLanguage value) async {
    state = state.copyWith(language: value);
    await _prefs.setString(DeviceSettingsKeys.language, value.name);
  }

  Future<void> setRecipeFontSize(double value) async {
    state = state.copyWith(recipeFontSize: value);
    await _prefs.setDouble(DeviceSettingsKeys.recipeFontSize, value);
  }

  Future<void> setRecipeSort(RecipeSort value) async {
    state = state.copyWith(recipeSort: value);
    await _prefs.setString(DeviceSettingsKeys.recipeSort, value.name);
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
