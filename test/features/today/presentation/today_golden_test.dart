@Tags(['golden'])
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/today/application/today_providers.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Heute ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.today,
        recipes: [samplePizza],
        brightness: brightness,
      );
      await app.screenshot('today_single_${brightness.name}');
    });

    testWidgets('Kein Netz ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.today,
        brightness: brightness,
        overrides: [
          recipesProvider.overrideWith(
            (ref) => Stream<List<Recipe>>.error(const Failure.network()),
          ),
        ],
      );
      await app.screenshot('today_offline_${brightness.name}');
    });
  }

  testWidgets('Heute mit Auswahl', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.today,
      // Gulasch als ältestes bekommt Grün, Pizza Gelb.
      recipes: sampleRecipes.take(2).toList(),
      overrides: [todayRandomProvider.overrideWithValue(Random(1))],
    );
    await app.screenshot('today_first');
    await tester.tap(find.text('Was anderes'));
    await tester.pumpAndSettle();
    await app.screenshot('today_second');
  });

  testWidgets('Heute auf der neutralen Farbe', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes,
      configure: (app) => app.prefs.setStringList('device.today_suggestion', [
        DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).toIso8601String(),
        'pizza',
      ]),
    );
    await app.screenshot('today_neutral');
  });

  testWidgets('Heute leer', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.today);
    await app.screenshot('today_empty');
  });

  testWidgets('Heute auf kleinem Schirm mit großer Schrift', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.today,
      recipes: sampleRecipes.take(2).toList(),
      width: 360,
      height: 640,
      textScale: 1.3,
      overrides: [todayRandomProvider.overrideWithValue(Random(1))],
    );
    await app.screenshot('today_small');
  });
}
