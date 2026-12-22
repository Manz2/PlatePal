@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  Future<AppHarness> pump(
    WidgetTester tester, {
    double height = 1070,
    List<Recipe>? recipes,
    Brightness brightness = Brightness.light,
  }) => AppHarness.pump(
    tester,
    location: Routes.recipes,
    recipes: recipes ?? sampleRecipes,
    height: height,
    brightness: brightness,
  );

  Future<void> openFilter(WidgetTester tester, {bool apply = false}) async {
    await tester.tap(
      find.byWidgetPredicate((it) => it is Tooltip && it.message == 'Filter'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetarisch'));
    if (apply) await tester.tap(find.text('Rezepte zeigen'));
    await tester.pumpAndSettle();
  }

  RecipeActions actions(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PlatePalApp)))
          .read(recipeActionsProvider.notifier);

  for (final brightness in Brightness.values) {
    testWidgets('Alle Rezepte ${brightness.name}', (tester) async {
      final app = await pump(tester, brightness: brightness);
      await app.screenshot('recipes_${brightness.name}');
    });

    testWidgets('Filterblatt ${brightness.name}', (tester) async {
      final app = await pump(tester, height: 844, brightness: brightness);
      await openFilter(tester);
      await app.screenshot('recipes_filter_${brightness.name}');
    });

    testWidgets('Änderungen warten ${brightness.name}', (tester) async {
      final app = await pump(
        tester,
        height: 844,
        brightness: brightness,
        recipes: [
          samplePizza.copyWith(hasPendingWrites: true),
          ...sampleRecipes.skip(1),
        ],
      );
      app.images.pending.value = {'bowl.jpg'};
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      await app.screenshot('recipes_pending_${brightness.name}');
      await tester.tap(find.text('2 Änderungen warten auf Netz'));
      await tester.pumpAndSettle();
      await app.screenshot('recipes_pending_sheet_${brightness.name}');
    });
  }

  testWidgets('Filter aktiv', (tester) async {
    final app = await pump(tester, height: 844);
    await openFilter(tester, apply: true);
    await app.screenshot('recipes_filtered');
  });

  testWidgets('Suche ohne Treffer', (tester) async {
    final app = await pump(tester, height: 844);
    await tester.enterText(find.byType(TextField), 'Lasagne');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await app.screenshot('recipes_no_match');
  });

  testWidgets('Gelöscht mit Rückgängig', (tester) async {
    final app = await pump(tester);
    actions(tester).delete(samplePizza);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await app.screenshot('recipes_deleted');
  });

  testWidgets('Änderung abgelehnt', (tester) async {
    final app = await pump(tester, height: 844);
    app.recipes.writeError = const Failure.permission();
    actions(tester).setFavorite('pizza', isFavorite: false);
    await tester.pumpAndSettle();
    await app.screenshot('recipes_failure');
  });

  testWidgets('Noch keine Rezepte', (tester) async {
    final app = await pump(tester, height: 844, recipes: const []);
    await app.screenshot('recipes_empty');
  });

  testWidgets('Kleiner Schirm mit großer Schrift', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.recipes,
      recipes: sampleRecipes,
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    await app.screenshot('recipes_small');
    await openFilter(tester);
    await app.screenshot('recipes_filter_small');
  });
}
