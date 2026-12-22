@Tags(['golden'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_image_picking.dart';

void main() {
  Future<AppHarness> pump(
    WidgetTester tester,
    String location, {
    Failure? failure,
    double width = 390,
    double height = 844,
    double textScale = 1,
  }) => AppHarness.pump(
    tester,
    location: location,
    width: width,
    height: height,
    textScale: textScale,
    overrides: [
      imagePickingProvider.overrideWithValue(
        FakeImagePicking()..photo = 'test/fixtures/images/kasa.jpg',
      ),
    ],
    configure: (app) => app.imports.handler = (_) async =>
        failure == null ? Completer<ImportedRecipe>().future : throw failure,
  );

  Future<void> enterLink(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'https://beispiel.de/pizza');
    await tester.pumpAndSettle();
  }

  testWidgets('Neues Rezept', (tester) async {
    final app = await pump(tester, Routes.newRecipe);
    await app.screenshot('neu');
  });

  testWidgets('Neues Rezept, klein mit großer Schrift', (tester) async {
    final app = await pump(
      tester,
      Routes.newRecipe,
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    await app.screenshot('neu_klein');
  });

  testWidgets('Import läuft', (tester) async {
    final app = await pump(tester, Routes.importPhoto);
    await app.screenshot('import_laeuft');
  });

  for (final (name, failure) in const [
    ('unlesbar', Failure.recipeImport(ImportFailureReason.noRecipe)),
    ('limit', Failure.recipeImport(ImportFailureReason.quotaExceeded)),
    ('offline', Failure.network()),
  ]) {
    testWidgets('Import-Fehler $name', (tester) async {
      final app = await pump(tester, Routes.importPhoto, failure: failure);
      await app.screenshot('import_fehler_$name');
    });
  }

  testWidgets('Rezept per Link', (tester) async {
    final app = await pump(tester, Routes.importLink);
    await enterLink(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await app.screenshot('link');
  });

  testWidgets('Link läuft', (tester) async {
    final app = await pump(tester, Routes.importLink);
    await enterLink(tester);
    await tester.tap(find.text('Rezept holen'));
    await tester.pumpAndSettle();
    await app.screenshot('link_laeuft');
  });

  testWidgets('Link-Fehler', (tester) async {
    final app = await pump(
      tester,
      Routes.importLink,
      failure: const Failure.recipeImport(ImportFailureReason.noRecipe),
    );
    await enterLink(tester);
    await tester.tap(find.text('Rezept holen'));
    await tester.pumpAndSettle();
    await app.screenshot('link_fehler');
  });
}
