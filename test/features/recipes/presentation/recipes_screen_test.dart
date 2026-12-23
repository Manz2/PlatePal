import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/presentation/list/deleted_band.dart';
import 'package:platepal/features/recipes/presentation/list/recipe_band.dart';
import 'package:platepal/shared/app_palette.dart';
import 'package:platepal/shared/widgets/page_states.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';

List<String> _bands(WidgetTester tester) => [
  for (final band in tester.widgetList<RecipeBand>(find.byType(RecipeBand)))
    band.recipe.id,
];

RecipeActions _actions(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PlatePalApp)))
        .read(recipeActionsProvider.notifier);

Finder _button(String label) =>
    find.byWidgetPredicate((it) => it is Tooltip && it.message == label);

List<Recipe> _many(int count) => [
  for (var i = count; i > 0; i--)
    Recipe(
      id: 'r$i',
      title: 'Rezept $i',
      createdAt: DateTime(2020).add(Duration(days: i)),
      updatedAt: DateTime(2020),
    ),
];

void main() {
  Future<AppHarness> pump(
    WidgetTester tester, {
    List<Recipe>? recipes,
    double height = 1100,
  }) => AppHarness.pump(
    tester,
    location: Routes.recipes,
    recipes: recipes ?? sampleRecipes,
    height: height,
  );

  testWidgets('Tippen sucht sofort, ein Tap öffnet das Rezept', (tester) async {
    final app = await pump(tester);
    expect(_bands(tester).first, 'pizza');
    await tester.enterText(find.byType(TextField), 'ricotta');
    await tester.pump();
    expect(_bands(tester), ['pizza']);
    await tester.tap(find.byType(RecipeBand));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('pizza'));
  });

  testWidgets('ohne Treffer: anlegen oder Suche löschen', (tester) async {
    final app = await pump(tester);
    await tester.enterText(find.byType(TextField), 'Lasagne');
    await tester.pump();
    expect(find.text('„Lasagne“ hast du noch nicht.'), findsOneWidget);
    await tester.tap(find.text('Lasagne anlegen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.createRecipe);
    expect(app.router.state.uri.queryParameters['title'], 'Lasagne');
    app.router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Suche löschen'));
    await tester.pumpAndSettle();
    expect(_bands(tester), hasLength(6));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('Filter und Sortierung gelten erst mit „Rezepte zeigen“', (
    tester,
  ) async {
    final app = await pump(tester);
    await tester.tap(_button('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetarisch'));
    await tester.tap(find.text('A bis Z'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Filter schließen'));
    await tester.pumpAndSettle();
    expect(_bands(tester), hasLength(6));
    expect(app.prefs.getString(DeviceSettingsKeys.recipeSort), isNull);

    await tester.tap(_button('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetarisch'));
    await tester.tap(find.text('A bis Z'));
    await tester.tap(find.text('Rezepte zeigen'));
    await tester.pumpAndSettle();
    expect(_bands(tester), ['asiatisch', 'bowl', 'pizza']);
    expect(app.prefs.getString(DeviceSettingsKeys.recipeSort), 'title');
    expect(_button('Filter, 1 aktiv'), findsOneWidget);
  });

  testWidgets('die Farben wechseln bei Sortierung und Suche regelmäßig', (
    tester,
  ) async {
    void expectRegular(List<String> order) {
      expect(_bands(tester), order);
      expect(
        [
          for (final band in tester.widgetList<RecipeBand>(
            find.byType(RecipeBand),
          ))
            band.tone.background,
        ],
        [
          for (var slot = order.length - 1; slot >= 0; slot--)
            AppPalette.light.band(slot).background,
        ],
      );
    }

    final app = await pump(tester);
    expectRegular([
      'pizza',
      'gulasch',
      'bowl',
      'spaghetti',
      'asiatisch',
      'schnitzel',
    ]);

    await tester.tap(_button('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A bis Z'));
    await tester.tap(find.text('Rezepte zeigen'));
    await tester.pumpAndSettle();
    expect(app.prefs.getString(DeviceSettingsKeys.recipeSort), 'title');
    expectRegular([
      'asiatisch',
      'gulasch',
      'bowl',
      'pizza',
      'schnitzel',
      'spaghetti',
    ]);

    await tester.enterText(find.byType(TextField), 'sch');
    await tester.pumpAndSettle();
    final found = _bands(tester);
    expect(found.length, inInclusiveRange(2, 5));
    expectRegular(found);
  });

  testWidgets('verbirgt nur der Filter Treffer, lässt er sich löschen', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(_button('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegan'));
    await tester.tap(find.text('Rezepte zeigen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Gulasch');
    await tester.pump();
    expect(find.text('Zu diesem Filter passt kein Rezept.'), findsOneWidget);
    await tester.tap(find.text('Filter löschen'));
    await tester.pump();
    expect(_bands(tester), ['gulasch']);
  });

  testWidgets('Rückgängig steht an der alten Stelle und holt zurück', (
    tester,
  ) async {
    await pump(tester);
    final place = tester.getTopLeft(find.text('Halloumi-Bowl mit Couscous')).dy;
    _actions(tester).delete(sampleRecipes[2]);
    await tester.pump();
    final offer = tester.getRect(find.byType(DeletedBand));
    expect(offer.top, lessThan(place));
    expect(offer.bottom, greaterThan(place));

    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.byType(DeletedBand), findsNothing);
    expect(_bands(tester)[2], 'bowl');
  });

  testWidgets('nach sechs Sekunden verschwindet das Angebot', (tester) async {
    final app = await pump(tester);
    _actions(tester).delete(samplePizza);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 5900));
    expect(find.byType(DeletedBand), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.byType(DeletedBand), findsNothing);
    expect(app.recipes.recipes.value, hasLength(5));
  });

  testWidgets('das Angebot kommt ins Bild und läuft außerhalb weiter', (
    tester,
  ) async {
    final all = _many(100);
    await pump(tester, recipes: all, height: 844);
    _actions(tester).delete(all[60]);
    await tester.pump();
    await tester.pump();
    expect(find.text('Rückgängig').hitTestable(), findsOneWidget);

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 6100));
    await tester.pump();
    expect(find.byType(DeletedBand, skipOffstage: false), findsNothing);
  });

  testWidgets('das letzte Rezept löschen: erst Angebot, dann leer', (
    tester,
  ) async {
    await pump(tester, recipes: [samplePizza]);
    _actions(tester).delete(samplePizza);
    await tester.pump();
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(find.text('Erstes Rezept anlegen'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Erstes Rezept anlegen'), findsOneWidget);
  });

  testWidgets('eine abgelehnte Änderung steht oben und lässt sich schließen', (
    tester,
  ) async {
    final app = await pump(tester);
    app.recipes.writeError = const Failure.permission();
    _actions(tester).delete(samplePizza);
    await tester.pumpAndSettle();
    const message = 'Die letzte Änderung konnte nicht gespeichert werden.';
    expect(find.text(message), findsOneWidget);
    expect(_bands(tester), contains('pizza'));
    expect(find.byType(DeletedBand), findsNothing);
    await tester.tap(_button('Schließen'));
    await tester.pump();
    expect(find.text(message), findsNothing);
  });

  testWidgets('Wartendes erscheint erst nach zwei Sekunden', (tester) async {
    final app = await pump(tester);
    void setPending({required bool pending}) => app.recipes.recipes.value = [
      samplePizza.copyWith(hasPendingWrites: pending),
      ...sampleRecipes.skip(1),
    ];

    setPending(pending: true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    setPending(pending: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('1 Änderung wartet auf Netz'), findsNothing);
    expect(find.text('Wartet auf Netz'), findsNothing);

    app.images.pending.value = {'gulasch.jpg'};
    setPending(pending: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump();
    expect(find.text('Wartet auf Netz'), findsNWidgets(2));
    await tester.tap(find.text('2 Änderungen warten auf Netz'));
    await tester.pumpAndSettle();
    expect(find.text('Noch nicht übertragen'), findsOneWidget);
    expect(find.text('Rezept geändert'), findsOneWidget);
    expect(find.text('Bilder fehlen noch'), findsOneWidget);
    await tester.tap(find.text('Alles klar'));
    await tester.pumpAndSettle();
    expect(find.text('Noch nicht übertragen'), findsNothing);
  });

  testWidgets('leer, lädt und Fehler sind eigene Zustände', (tester) async {
    final app = await pump(tester, recipes: const []);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Erstes Rezept anlegen'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.newRecipe);
    await tester.pumpWidget(const SizedBox());

    await AppHarness.pump(
      tester,
      location: Routes.recipes,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => const Stream<List<Recipe>>.empty(broadcast: true),
        ),
      ],
      settle: false,
    );
    expect(find.byType(LoadingPlate), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    var fail = true;
    await AppHarness.pump(
      tester,
      location: Routes.recipes,
      overrides: [
        recipesProvider.overrideWith(
          (ref) => fail
              ? Stream<List<Recipe>>.error(const Failure.network())
              : Stream.value(sampleRecipes),
        ),
      ],
    );
    fail = false;
    await tester.tap(find.text('Noch mal laden'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeBand), findsWidgets);
  });

  testWidgets('500 Rezepte: nur Sichtbares wird gebaut', (tester) async {
    await pump(tester, recipes: _many(500), height: 844);
    expect(
      find.byType(RecipeBand, skipOffstage: false).evaluate().length,
      lessThan(12),
    );
    await tester.enterText(find.byType(TextField), 'rezept 499');
    await tester.pump();
    expect(_bands(tester), ['r499']);
  });

  testWidgets('kleiner Schirm und große Schrift passen', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.recipes,
      recipes: [
        samplePizza.copyWith(
          title: 'Kartoffel-Spinat-Auflauf mit sehr langem Namen und Käse',
          hasPendingWrites: true,
        ),
        ...sampleRecipes.skip(1),
      ],
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    _actions(tester).delete(app.recipes.recipes.value.first);
    await tester.pump();
    expect(find.byType(DeletedBand), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(_button('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rezepte zeigen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lasagne');
    await tester.pumpAndSettle();
    expect(find.text('Lasagne anlegen'), findsOneWidget);
  });
}
