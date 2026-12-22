@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/router.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Favoriten ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.favorites,
        recipes: [
          for (final recipe in sampleRecipes.take(4))
            recipe.copyWith(isFavorite: true),
        ],
        brightness: brightness,
      );
      await app.screenshot('favorites_${brightness.name}');
    });
  }

  testWidgets('Favoriten leer', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.favorites);
    await app.screenshot('favorites_empty');
  });
}
