import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/shared/widgets/page_states.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  testWidgets('zeigt nur Favoriten und öffnet das Rezept', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.favorites,
      recipes: sampleRecipes,
    );
    expect(find.text('Pizza mit Spinat und Ricotta'), findsOneWidget);
    expect(find.text('Gulasch mit Paprika'), findsNothing);
    await tester.tap(find.text('Spaghetti Bolognese'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('spaghetti'));
  });

  testWidgets('leer: führt zu den Rezepten', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.favorites);
    await tester.tap(find.text('Rezepte ansehen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipes);
  });

  testWidgets('lädt und Fehler sind eigene Zustände', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.favorites,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => const Stream<List<Recipe>>.empty(broadcast: true),
        ),
      ],
      settle: false,
    );
    expect(find.byType(LoadingPlate), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await AppHarness.pump(
      tester,
      location: Routes.favorites,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => Stream<List<Recipe>>.error(const Failure.permission()),
        ),
      ],
    );
    expect(
      find.text('Das ist für dieses Konto nicht erlaubt.'),
      findsOneWidget,
    );
    expect(find.text('Kein Netz in der Küche'), findsNothing);
  });

  testWidgets('kleiner Schirm und große Schrift passen', (tester) async {
    for (final recipes in [sampleRecipes, const <Recipe>[]]) {
      await AppHarness.pump(
        tester,
        location: Routes.favorites,
        recipes: recipes,
        width: 360,
        height: 640,
        textScale: 1.3,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });
}
