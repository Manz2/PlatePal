import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/finders.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  Future<AppHarness> pump(WidgetTester tester, {int start = 0}) =>
      AppHarness.pump(
        tester,
        location: Routes.recipePhotos('pizza', start: start),
        recipes: [samplePizza],
      );

  testWidgets('blättert durch die Bilder und schließt', (tester) async {
    final app = await pump(tester);
    expect(find.text('Bild 1 von 3'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Bild 2 von 3'), findsOneWidget);
    await tester.tap(findIconButton('Schließen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('pizza'));
  });

  testWidgets('gezoomt verschiebt Wischen das Bild, statt zu blättern', (
    tester,
  ) async {
    await pump(tester);
    final center = tester.getCenter(find.byType(PageView));
    final left = await tester.startGesture(center - const Offset(20, 0));
    final right = await tester.startGesture(center + const Offset(20, 0));
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await left.moveBy(const Offset(-20, 0));
      await right.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Bild 1 von 3'), findsOneWidget);
  });

  testWidgets('ein unmöglicher Start landet beim letzten Bild', (tester) async {
    await pump(tester, start: 99);
    expect(find.text('Bild 3 von 3'), findsOneWidget);
  });

  testWidgets('entfernte Bilder stören nicht', (tester) async {
    final app = await pump(tester, start: 2);
    app.recipes.recipes.value = [
      samplePizza.copyWith(attachments: [samplePizza.attachments.first]),
    ];
    await tester.pumpAndSettle();
    expect(find.text('Bild 2 von 2'), findsOneWidget);
    app.recipes.recipes.value = [
      samplePizza.copyWith(cover: null, attachments: []),
    ];
    await tester.pumpAndSettle();
    expect(find.text('Hier gibt es keine Bilder.'), findsOneWidget);
  });
}
