import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../../helpers/app_harness.dart';
import '../../../../helpers/fake_image_picking.dart';
import '../../../../helpers/sample_recipes.dart';

void main() {
  late FakeImagePicking picking;
  setUp(() => picking = FakeImagePicking());

  // Hoch genug, damit alle Felder gebaut sind.
  Future<AppHarness> pump(
    WidgetTester tester,
    String location, {
    List<Recipe>? recipes,
    ImportedRecipe? imported,
    double width = 390,
    double height = 2600,
    double textScale = 1,
  }) => AppHarness.pump(
    tester,
    location: location,
    recipes: recipes ?? sampleRecipes,
    width: width,
    height: height,
    textScale: textScale,
    overrides: [
      imagePickingProvider.overrideWithValue(picking),
      if (imported != null)
        importResultProvider.overrideWith(() => _Result(imported)),
    ],
  );

  /// Öffnet den Editor über die Rezeptseite, damit es ein Zurück gibt.
  Future<AppHarness> openPizza(WidgetTester tester) async {
    final app = await pump(tester, Routes.profile);
    app.router.push(Routes.editRecipe('pizza')).ignore();
    await tester.pumpAndSettle();
    return app;
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    ),
    matching: find.byType(TextField),
  );

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  testWidgets('legt ein Rezept an und zeigt es', (tester) async {
    final app = await pump(tester, Routes.createRecipeNamed('Brot'));
    expect(find.text('Neues Rezept'), findsOneWidget);
    expect(find.text('Brot'), findsOneWidget);

    await tester.enterText(field('Zutat 1'), 'Mehl');
    await tester.enterText(field('Menge'), '500 g');
    // Enter in der letzten Zutat legt die nächste an.
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(field('Zutat 2'), findsOneWidget);
    expect(
      tester.widget<TextField>(field('Zutat 2')).focusNode!.hasFocus,
      isTrue,
    );
    await tester.enterText(field('Schritt 1'), 'Kneten.');
    await tester.enterText(field('Dauer in Minuten'), '90');
    await tester.tap(find.text('Vegan'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(app.location, Routes.recipe('new-0'));
    final recipe = app.recipes.recipes.value.first;
    expect(recipe.title, 'Brot');
    expect(recipe.totalMinutes, 90);
    expect(recipe.servings, isNull);
    expect(recipe.diets, {Diet.vegan});
    expect(recipe.steps, ['Kneten.']);
    expect(recipe.ingredients, const [
      Ingredient(name: 'Mehl', rawAmount: '500 g', quantity: 500, unit: 'g'),
    ]);
  });

  testWidgets('fehlende Angaben stehen an ihren Feldern', (tester) async {
    final app = await pump(tester, Routes.createRecipe);
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.createRecipe);
    expect(find.text('3 Angaben fehlen noch.'), findsOneWidget);
    expect(find.text('Gib dem Rezept einen Namen.'), findsOneWidget);
    expect(find.text('Trag mindestens eine Zutat ein.'), findsOneWidget);
    expect(find.text('Beschreib mindestens einen Schritt.'), findsOneWidget);

    await tester.enterText(field('Name'), 'Brot');
    await tester.pumpAndSettle();
    expect(find.text('2 Angaben fehlen noch.'), findsOneWidget);
    expect(find.text('Gib dem Rezept einen Namen.'), findsNothing);
  });

  testWidgets('ein falscher Link hält das Speichern auf', (tester) async {
    await openPizza(tester);
    await tester.enterText(field('Link (wenn du magst)'), 'Omas Buch');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Der Link muss mit https:// beginnen.'), findsNWidgets(2));
  });

  testWidgets('ohne Änderung schließt der Editor ohne Nachfrage', (
    tester,
  ) async {
    final app = await openPizza(tester);
    await tester.tap(find.bySemanticsLabel('Verwerfen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.profile);
  });

  testWidgets('Zurück fragt nach, bevor Eingaben verloren gehen', (
    tester,
  ) async {
    final app = await openPizza(tester);
    await tester.enterText(field('Name'), 'Andere Pizza');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Änderungen verwerfen?'), findsOneWidget);
    await tester.tap(find.text('Weiter bearbeiten'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.editRecipe('pizza'));
    expect(find.text('Andere Pizza'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Verwerfen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.profile);
    expect(app.recipes.recipes.value.first, samplePizza);
  });

  testWidgets('Zeilen lassen sich verschieben und entfernen', (tester) async {
    final app = await openPizza(tester);
    final handles = find.byType(ReorderableDragStartListener);
    final gesture = await tester.startGesture(tester.getCenter(handles.first));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Zutat 3 entfernen'));
    await tester.tap(find.bySemanticsLabel('Schritt 1 entfernen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(app.location, Routes.profile);
    final saved = app.recipes.recipes.value.first;
    final [teig, tomaten, _, ...rest] = samplePizza.ingredients;
    expect(saved.ingredients, [tomaten, teig, ...rest]);
    expect(saved.steps, samplePizza.steps.skip(1));
  });

  testWidgets('Titelbild ändern und entfernen, Anhang entfernen', (
    tester,
  ) async {
    picking.galleryImage = 'test/fixtures/images/burger.jpg';
    final app = await openPizza(tester);
    await tester.tap(find.bySemanticsLabel('Foto ändern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aus der Galerie'));
    await tester.pumpAndSettle();
    expect(app.images.added, [picking.galleryImage]);

    await tester.tap(find.bySemanticsLabel('Foto ändern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foto entfernen'));
    await tester.pumpAndSettle();
    expect(find.text('Foto hinzufügen'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bild 1 entfernen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final saved = app.recipes.recipes.value.first;
    expect(saved.cover, isNull);
    expect(saved.attachments, [sampleImage('steak')]);
    // Nur das nie gespeicherte neue Bild wird freigegeben.
    expect(app.images.discarded.map((image) => image.path), [
      picking.galleryImage,
    ]);
  });

  testWidgets('Löschen fragt nach und führt zur Liste', (tester) async {
    final app = await openPizza(tester);
    await tester.tap(find.text('Rezept löschen'));
    await tester.pumpAndSettle();
    expect(find.text('Pizza mit Spinat und Ricotta löschen?'), findsOneWidget);
    await tester.tap(find.text('Rezept löschen').last);
    // Kein pumpAndSettle: Es liefe, bis die Frist für „Rückgängig“ um ist.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(app.location, Routes.recipes);
    expect(app.recipes.recipes.value, isNot(contains(samplePizza)));

    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(app.recipes.recipes.value, contains(samplePizza));
  });

  testWidgets('nach dem Import sind unsichere Stellen markiert', (
    tester,
  ) async {
    await pump(tester, Routes.createRecipe, imported: importedSpaetzle);
    expect(find.text('Rezept prüfen'), findsOneWidget);
    expect(find.text('Bitte prüfen'), findsNWidgets(2));
    expect(find.textContaining('schwer zu lesen'), findsOneWidget);
    expect(container(tester).read(importResultProvider), isNull);

    // Bearbeitet gilt als geprüft.
    await tester.enterText(field('Schritt 2'), 'Durch die Presse drücken.');
    await tester.enterText(field('Zutat 2'), 'Eier (Größe M)');
    await tester.pumpAndSettle();
    expect(find.text('Bitte prüfen'), findsNothing);
    expect(find.textContaining('schwer zu lesen'), findsNothing);

    // Ein Import ist Arbeit, die nicht still verloren gehen darf.
    await tester.tap(find.bySemanticsLabel('Verwerfen'));
    await tester.pumpAndSettle();
    expect(find.text('Änderungen verwerfen?'), findsOneWidget);
  });

  testWidgets('ein verschwundenes Rezept führt zur Liste', (tester) async {
    final app = await pump(tester, Routes.editRecipe('weg'), height: 844);
    expect(find.text('Dieses Rezept gibt es nicht mehr.'), findsOneWidget);
    await tester.tap(find.text('Zu allen Rezepten'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipes);
  });

  testWidgets('lassen sich die Rezepte nicht laden, steht das da', (
    tester,
  ) async {
    var fails = true;
    await AppHarness.pump(
      tester,
      location: Routes.editRecipe('pizza'),
      overrides: [
        recipesProvider.overrideWith(
          (ref) => fails
              ? Stream.error(const Failure.network())
              : Stream.value(sampleRecipes),
        ),
      ],
    );
    expect(find.text('Kein Netz in der Küche'), findsOneWidget);
    fails = false;
    await tester.tap(find.text('Noch mal laden'));
    await tester.pumpAndSettle();
    expect(find.text('Rezept bearbeiten'), findsOneWidget);
  });

  testWidgets('passt auf kleine Schirme mit großer Schrift', (tester) async {
    await pump(
      tester,
      Routes.editRecipe('pizza'),
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    for (var i = 0; i < 12; i++) {
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -400),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('Rezept löschen'), findsOneWidget);
  });
}

class _Result extends ImportResult {
  _Result(this._initial);

  final ImportedRecipe _initial;

  @override
  ImportedRecipe? build() => _initial;
}
