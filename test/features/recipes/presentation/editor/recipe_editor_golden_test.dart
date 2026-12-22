@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';

import '../../../../helpers/app_harness.dart';
import '../../../../helpers/sample_recipes.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Rezept bearbeiten ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.editRecipe('pizza'),
        recipes: sampleRecipes,
        brightness: brightness,
        height: 2540,
      );
      await app.screenshot('editor_bearbeiten_${brightness.name}');
    });
  }

  testWidgets('Angaben fehlen', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.createRecipe,
      height: 1700,
    );
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    await app.screenshot('editor_angaben_fehlen');
  });

  testWidgets('Verwerfen', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.editRecipe('pizza'),
      recipes: sampleRecipes,
    );
    await tester.enterText(find.byType(TextField).first, 'Andere Pizza');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Verwerfen'));
    await tester.pumpAndSettle();
    await app.screenshot('editor_verwerfen');
  });

  testWidgets('Titelbild ändern', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.editRecipe('pizza'),
      recipes: sampleRecipes,
    );
    await tester.tap(find.bySemanticsLabel('Foto ändern'));
    await tester.pumpAndSettle();
    await app.screenshot('editor_titelbild');
  });

  for (final brightness in Brightness.values) {
    testWidgets('Rezept prüfen ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.createRecipe,
        brightness: brightness,
        height: 2000,
        overrides: [
          importResultProvider.overrideWith(() => _Result(importedSpaetzle)),
        ],
      );
      await app.screenshot('editor_pruefen_${brightness.name}');
    });
  }

  testWidgets('kleiner Schirm, große Schrift', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.editRecipe('pizza'),
      recipes: sampleRecipes,
      width: 360,
      height: 3280,
      textScale: 1.3,
    );
    await app.screenshot('editor_klein');
  });
}

class _Result extends ImportResult {
  _Result(this._initial);

  final ImportedRecipe _initial;

  @override
  ImportedRecipe? build() => _initial;
}
