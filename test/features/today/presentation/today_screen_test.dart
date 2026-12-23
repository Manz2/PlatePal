import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/core/time/clock_provider.dart';
import 'package:platepal/features/recipes/application/recipe_list_providers.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/today/application/today_providers.dart';
import 'package:platepal/shared/app_palette.dart';
import 'package:platepal/shared/widgets/color_page.dart';
import 'package:platepal/shared/widgets/page_states.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

final _titles = {for (final recipe in sampleRecipes) recipe.title};

String _shown(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data)
    .firstWhere(_titles.contains)!;

void main() {
  final overrides = <Override>[
    todayRandomProvider.overrideWithValue(Random(1)),
  ];

  testWidgets('„Was anderes“ geht alle Rezepte durch', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes,
      overrides: overrides,
    );
    final seen = {_shown(tester)};
    for (var i = 1; i < sampleRecipes.length; i++) {
      await tester.tap(find.text('Was anderes'));
      await tester.pumpAndSettle();
      seen.add(_shown(tester));
    }
    expect(seen, _titles);
  });

  testWidgets('der Vorschlag übersteht Neustart, nicht den Tageswechsel', (
    tester,
  ) async {
    var now = DateTime(2026, 1, 10, 9);
    final app = await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes,
      overrides: [
        ...overrides,
        clockProvider.overrideWithValue(Clock(() => now)),
      ],
    );
    await tester.tap(find.text('Was anderes'));
    await tester.pumpAndSettle();
    final chosen = _shown(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PlatePalApp)),
    )..invalidate(todayRecipeProvider);
    await tester.pumpAndSettle();
    expect(_shown(tester), chosen);
    expect(
      app.prefs.getStringList(DeviceSettingsKeys.todaySuggestion),
      hasLength(3),
    );

    now = DateTime(2026, 1, 11, 7);
    container.read(todayRecipeProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(_shown(tester), isNot(chosen));
  });

  testWidgets('die Farbe ist dieselbe wie in der Liste', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes,
      overrides: overrides,
    );
    final id = sampleRecipes
        .firstWhere((recipe) => recipe.title == _shown(tester))
        .id;
    final slots = ProviderScope.containerOf(
      tester.element(find.byType(PlatePalApp)),
    ).read(recipeColorSlotsProvider);
    expect(
      tester.widget<ColorPage>(find.byType(ColorPage)).tone.background,
      AppPalette.light.band(slots[id]!).background,
    );
  });

  testWidgets('auf einem normalen Handy passt alles ohne Scrollen', (
    tester,
  ) async {
    for (final recipes in [
      [samplePizza],
      const <Recipe>[],
    ]) {
      await AppHarness.pump(tester, location: Routes.today, recipes: recipes);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.maxScrollExtent, 0);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('„Das koch ich“ öffnet das Rezept', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: [samplePizza],
    );
    expect(find.text('Was anderes'), findsNothing);
    await tester.tap(find.text('Das koch ich'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('pizza'));
  });

  testWidgets('ohne Rezepte führen die Knöpfe zum Import', (tester) async {
    for (final (label, path) in const [
      ('Rezept abfotografieren', Routes.importPhoto),
      ('Bild aus der Galerie', Routes.importPhoto),
      ('Link einfügen', Routes.importLink),
    ]) {
      final app = await AppHarness.pump(tester, location: Routes.today);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(app.location, path);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Fehler lässt sich mit „Noch mal laden“ beheben', (tester) async {
    var fail = true;
    await AppHarness.pump(
      tester,
      location: Routes.today,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => fail
              ? Stream<List<Recipe>>.error(const Failure.network())
              : Stream.value([samplePizza]),
        ),
      ],
    );
    expect(find.text('Kein Netz in der Küche'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Noch mal laden'));
    await tester.pumpAndSettle();
    expect(find.text(samplePizza.title), findsOneWidget);
  });

  testWidgets('zeigt beim Laden einen Teller', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.today,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => const Stream<List<Recipe>>.empty(broadcast: true),
        ),
      ],
      settle: false,
    );
    expect(find.byType(LoadingPlate), findsOneWidget);
  });

  testWidgets('kleiner Schirm und große Schrift passen', (tester) async {
    for (final (recipes, action) in [
      (sampleRecipes, 'Was anderes'),
      (const <Recipe>[], 'Link einfügen'),
    ]) {
      await AppHarness.pump(
        tester,
        location: Routes.today,
        recipes: recipes,
        width: 360,
        height: 640,
        textScale: 1.3,
        overrides: overrides,
      );
      await tester.scrollUntilVisible(
        find.text(action),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('der Wechsel ist animiert, außer Animationen sind aus', (
    tester,
  ) async {
    await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes,
      overrides: overrides,
    );
    Color page() =>
        tester.widget<ColorPage>(find.byType(ColorPage)).tone.background;

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    final before = page();
    await tester.tap(find.text('Was anderes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final during = page();
    await tester.pumpAndSettle();
    expect(during, isNot(before));
    expect(during, isNot(page()));
  });
}
