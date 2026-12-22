import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/device/link_opener.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/finders.dart';
import '../../../helpers/sample_recipes.dart';

void main() {
  Future<AppHarness> pump(
    WidgetTester tester, {
    Recipe? recipe,
    double width = 390,
    double height = 1900,
    double textScale = 1,
    Uri? Function(Uri uri)? onOpen,
    bool canOpen = true,
  }) => AppHarness.pump(
    tester,
    location: Routes.recipe('pizza'),
    recipes: [recipe ?? samplePizza, ...sampleRecipes.skip(1)],
    width: width,
    height: height,
    textScale: textScale,
    overrides: [
      openLinkProvider.overrideWithValue((uri) async {
        onOpen?.call(uri);
        return canOpen;
      }),
    ],
  );

  testWidgets('rechnet Portionen um und gibt sie an den Kochmodus weiter', (
    tester,
  ) async {
    final app = await pump(tester);
    expect(find.text('40 Minuten · Vegetarisch'), findsOneWidget);
    expect(find.text('2 Portionen'), findsOneWidget);
    expect(find.text('150 g'), findsOneWidget);

    await tester.tap(findIconButton('Eine Portion mehr'));
    await tester.pump();
    await tester.tap(findIconButton('Eine Portion mehr'));
    await tester.pump();
    expect(find.text('4 Portionen'), findsOneWidget);
    expect(find.text('300 g'), findsOneWidget);
    expect(find.text('etwas'), findsOneWidget);

    await tester.tap(find.text('Jetzt kochen'));
    await tester.pumpAndSettle();
    expect(
      app.router.state.uri.toString(),
      Routes.cookRecipe('pizza', servings: 4),
    );
  });

  testWidgets('weniger als eine Portion gibt es nicht', (tester) async {
    await pump(tester, recipe: samplePizza.copyWith(servings: 1));
    await tester.tap(findIconButton('Eine Portion weniger'));
    await tester.pump();
    expect(find.text('1 Portion'), findsOneWidget);
  });

  testWidgets('ohne Portionen steht nur der Originaltext da', (tester) async {
    await pump(tester, recipe: samplePizza.copyWith(servings: null));
    expect(find.textContaining('Portion'), findsNothing);
    expect(find.text('150 g'), findsOneWidget);
  });

  testWidgets('Zutaten lassen sich abhaken', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    Matcher checked(bool value) =>
        isSemantics(isChecked: value, hasTapAction: true);
    final row = find.text('Ricotta');
    expect(tester.getSemantics(row), checked(false));
    await tester.tap(row);
    await tester.pump();
    expect(tester.getSemantics(row), checked(true));
    await tester.tap(row);
    await tester.pump();
    expect(tester.getSemantics(row), checked(false));
    semantics.dispose();
  });

  testWidgets('das Herz schaltet den Favoriten um', (tester) async {
    final app = await pump(tester);
    await tester.tap(findIconButton('Favorit entfernen'));
    await tester.pumpAndSettle();
    expect(app.recipes.recipes.value.first.isFavorite, isFalse);
    await tester.tap(findIconButton('Zu Favoriten'));
    await tester.pumpAndSettle();
    expect(app.recipes.recipes.value.first.isFavorite, isTrue);
  });

  testWidgets('ein abgelehntes Schreiben steht als Hinweis da', (tester) async {
    final app = await pump(tester);
    app.recipes.writeError = const Failure.permission();
    await tester.tap(findIconButton('Favorit entfernen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Die letzte Änderung konnte nicht gespeichert werden.'),
      findsOneWidget,
    );
  });

  testWidgets('Menü führt zum Bearbeiten', (tester) async {
    final app = await pump(tester);
    await tester.tap(findIconButton('Bearbeiten oder löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.editRecipe('pizza'));
  });

  testWidgets('Löschen fragt nach und führt zur Liste', (tester) async {
    final app = await pump(tester);
    Future<void> openConfirm() async {
      await tester.tap(findIconButton('Bearbeiten oder löschen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Löschen'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pizza mit Spinat und Ricotta löschen?'),
        findsOneWidget,
      );
    }

    await openConfirm();
    await tester.tap(find.text('Behalten'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('pizza'));
    expect(app.recipes.recipes.value, hasLength(6));

    await openConfirm();
    await tester.tap(find.text('Rezept löschen'));
    await tester.pump();
    expect(find.text('Dieses Rezept gibt es nicht mehr.'), findsNothing);
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipes);
    expect(app.recipes.recipes.value, hasLength(5));
  });

  testWidgets('„wartet auf Netz“ erscheint erst nach zwei Sekunden', (
    tester,
  ) async {
    final app = await pump(
      tester,
      recipe: samplePizza.copyWith(hasPendingWrites: true),
    );
    final pill = find.text('Gespeichert, wartet auf Netz');
    await tester.pump(const Duration(milliseconds: 1500));
    expect(pill, findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(pill, findsOneWidget);
    app.recipes.recipes.value = [samplePizza];
    await tester.pumpAndSettle();
    expect(pill, findsNothing);
  });

  testWidgets('Teller und Anhänge öffnen das richtige Bild', (tester) async {
    final app = await pump(tester);
    Future<void> check(int number) async {
      await tester.tap(find.bySemanticsLabel('Bild $number ansehen'));
      await tester.pumpAndSettle();
      expect(find.text('Bild $number von 3'), findsOneWidget);
      app.router.pop();
      await tester.pumpAndSettle();
    }

    await check(1);
    await check(2);
    await check(3);
  });

  testWidgets('ohne Titelbild zählt der erste Anhang als Bild 1', (
    tester,
  ) async {
    await pump(tester, recipe: samplePizza.copyWith(cover: null));
    await tester.tap(find.bySemanticsLabel('Bild 2 ansehen'));
    await tester.pumpAndSettle();
    expect(find.text('Bild 2 von 2'), findsOneWidget);
  });

  testWidgets('der Link öffnet die Webseite', (tester) async {
    final opened = <Uri>[];
    await pump(
      tester,
      recipe: samplePizza.copyWith(sourceUrl: 'https://example.com/pizza'),
      onOpen: (uri) {
        opened.add(uri);
        return null;
      },
    );
    await tester.tap(find.text('Zur Webseite'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://example.com/pizza')]);
    expect(find.textContaining('nicht öffnen'), findsNothing);
  });

  testWidgets('sagt Bescheid, wenn sich der Link nicht öffnet', (tester) async {
    await pump(
      tester,
      recipe: samplePizza.copyWith(sourceUrl: 'https://example.com'),
      canOpen: false,
    );
    await tester.tap(find.text('Zur Webseite'));
    await tester.pumpAndSettle();
    expect(find.text('Die Seite lässt sich nicht öffnen.'), findsOneWidget);
  });

  for (final url in ['javascript:alert(1)', 'file:///etc', 'kein Link', '']) {
    testWidgets('kein Link bei „$url“', (tester) async {
      await pump(tester, recipe: samplePizza.copyWith(sourceUrl: url));
      expect(find.text('Zur Webseite'), findsNothing);
    });
  }

  testWidgets('leere Abschnitte fehlen', (tester) async {
    await pump(
      tester,
      recipe: Recipe(
        id: 'pizza',
        title: 'Leer',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    for (final text in [
      'Zutaten',
      'Zubereitung',
      'Fotos und Zettel',
      'Jetzt kochen',
    ]) {
      expect(find.text(text), findsNothing);
    }
  });

  testWidgets('Zurück ohne Vorgänger führt zur Liste', (tester) async {
    final app = await pump(tester);
    await tester.tap(findIconButton('Zurück'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipes);
  });

  testWidgets('nicht gefunden führt zur Liste', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.recipe('weg'),
      recipes: sampleRecipes,
    );
    expect(find.text('Dieses Rezept gibt es nicht mehr.'), findsOneWidget);
    await tester.tap(find.text('Zu allen Rezepten'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipes);
  });

  testWidgets('lädt', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.recipe('pizza'),
      recipes: sampleRecipes,
      settle: false,
    );
    expect(find.text('Lädt'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Lädt'), findsNothing);
  });

  testWidgets('Fehler lässt sich wiederholen', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.recipe('weg'),
      configure: (app) => app.recipes.recipes.value = const [],
    );
    app.recipes.recipes.addError(const Failure.network());
    await tester.pumpAndSettle();
    expect(find.textContaining('Kein Netz'), findsOneWidget);
    await tester.tap(find.text('Noch mal versuchen'));
    await tester.pumpAndSettle();
    expect(find.text('Dieses Rezept gibt es nicht mehr.'), findsOneWidget);
  });

  for (final (width, height, textScale) in const [
    (360.0, 640.0, 1.0),
    (360.0, 640.0, 1.3),
    (320.0, 640.0, 1.3),
  ]) {
    testWidgets('passt auf $width × $height bei Schrift $textScale', (
      tester,
    ) async {
      final app = await pump(
        tester,
        recipe: samplePizza.copyWith(
          hasPendingWrites: true,
          sourceUrl: 'https://example.com',
        ),
        width: width,
        height: height,
        textScale: textScale,
      );
      await tester.pump(const Duration(seconds: 3));
      final button = tester.getRect(find.text('Jetzt kochen'));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Jetzt kochen')), button);
      // Der Knopf verdeckt die letzten Bilder nicht.
      expect(
        tester.getRect(find.bySemanticsLabel('Bild 3 ansehen')).bottom,
        lessThan(button.top),
      );
      app.router.push(Routes.recipePhotos('pizza')).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Bild 1 von 3'), findsOneWidget);
    });
  }

  testWidgets('Knöpfe sind groß genug und benannt', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(find.text('Zutaten')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });
}
