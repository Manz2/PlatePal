@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/finders.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  Future<AppHarness> pump(
    WidgetTester tester, {
    double height = 844,
    Brightness brightness = Brightness.light,
    bool pending = false,
  }) => AppHarness.pump(
    tester,
    location: Routes.recipe('pizza'),
    recipes: [
      samplePizza.copyWith(
        hasPendingWrites: pending,
        sourceUrl: 'https://example.com',
      ),
    ],
    height: height,
    brightness: brightness,
  );

  for (final brightness in Brightness.values) {
    testWidgets('Rezept ${brightness.name}', (tester) async {
      final app = await pump(tester, height: 1900, brightness: brightness);
      await tester.tap(find.text('Ricotta'));
      await tester.pumpAndSettle();
      await app.screenshot('recipe_${brightness.name}');
    });
  }

  testWidgets('wartet auf Netz', (tester) async {
    final app = await pump(tester, pending: true);
    await tester.pump(const Duration(seconds: 3));
    await app.screenshot('recipe_pending');
  });

  testWidgets('gescrollt', (tester) async {
    final app = await pump(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await app.screenshot('recipe_scrolled');
  });

  testWidgets('Menü und Löschen', (tester) async {
    final app = await pump(tester);
    await tester.tap(findIconButton('Bearbeiten oder löschen'));
    await tester.pumpAndSettle();
    await app.screenshot('recipe_menu');
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    await app.screenshot('recipe_delete');
  });

  testWidgets('Foto groß', (tester) async {
    final app = await pump(tester);
    app.router.push(Routes.recipePhotos('pizza')).ignore();
    await tester.pumpAndSettle();
    await app.screenshot('recipe_photo');
  });

  testWidgets('nicht gefunden', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.recipe('weg'));
    await app.screenshot('recipe_not_found');
  });
}
