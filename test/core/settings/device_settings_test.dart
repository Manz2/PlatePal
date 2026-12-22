import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/settings/device_settings.dart';

import '../../helpers/fake_prefs.dart';

void main() {
  late FakePrefs prefs;

  ProviderContainer container() => ProviderContainer.test(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );

  setUp(() => prefs = FakePrefs());

  test('ohne gespeicherte Werte gelten die Standards', () {
    expect(container().read(deviceSettingsProvider), const DeviceSettings());
  });

  test('Änderungen überstehen einen Neustart', () async {
    final notifier = container().read(deviceSettingsProvider.notifier);
    await notifier.setAppearance(Appearance.dark);
    await notifier.setLanguage(AppLanguage.en);
    await notifier.setRecipeFontSize(26);
    await notifier.setRecipeSort(RecipeSort.title);

    expect(
      container().read(deviceSettingsProvider),
      const DeviceSettings(
        appearance: Appearance.dark,
        language: AppLanguage.en,
        recipeFontSize: 26,
        recipeSort: RecipeSort.title,
      ),
    );
  });

  test('unbekannte und zu große Werte fallen auf Gültiges zurück', () {
    prefs.values[DeviceSettingsKeys.appearance] = 'neon';
    prefs.values[DeviceSettingsKeys.recipeFontSize] = 99.0;
    final settings = container().read(deviceSettingsProvider);
    expect(settings.appearance, Appearance.system);
    expect(settings.recipeFontSize, DeviceSettings.maxFontSize);
  });
}
