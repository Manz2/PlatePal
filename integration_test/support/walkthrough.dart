import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/features/cooking/presentation/widgets/timer_bar.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/recipes/presentation/editor/editor_header.dart';
import 'package:platepal/features/recipes/presentation/editor/editor_rows.dart';
import 'package:platepal/features/recipes/presentation/list/recipe_band.dart';
import 'package:platepal/features/recipes/presentation/list/recipe_filter_sheet.dart';
import 'package:platepal/features/recipes/presentation/list/recipe_list_header.dart';
import 'package:platepal/features/settings/presentation/profile_row.dart';
import 'package:platepal/l10n/app_localizations_de.dart';
import 'package:platepal/shared/widgets/buttons.dart';

import 'robot.dart';

/// Was der Durchlauf außerhalb der Oberfläche braucht. Im Emulator steckt
/// echtes Firebase dahinter, im Widget-Test Fakes.
abstract interface class WalkthroughBackend {
  /// Bestätigt die Adresse, als hätte jemand auf den Link in der Mail getippt.
  Future<void> confirmEmail(String email);

  /// Genau ein Rezept [title] liegt auf dem Server, mit [favorite] und allen
  /// Bildern in den vereinbarten Größen.
  Future<void> expectStored(
    String title, {
    required bool favorite,
    required bool cover,
  });

  /// Kein Rezept [title] auf dem Server.
  Future<void> expectNotStored(String title);

  /// Das Titelbild von [title] liegt wieder auf dem Gerät.
  Future<void> expectDownloaded(String title);

  Future<void> screenshot(String name);
}

/// Passwort des Kontos, das der Durchlauf anlegt und wieder löscht.
const walkthroughPassword = 'nur-im-emulator';

/// Feste Antwort statt der KI.
const walkthroughImport = ImportedRecipe(
  title: 'Käsespätzle',
  description: 'Von Oma, für kalte Tage',
  servings: 4,
  totalMinutes: 45,
  ingredients: [
    ImportedIngredient(
      ingredient: Ingredient(
        name: 'Mehl',
        rawAmount: '400 g',
        quantity: 400,
        unit: 'g',
      ),
    ),
    ImportedIngredient(
      ingredient: Ingredient(
        name: 'Bergkäse',
        rawAmount: '250 g',
        quantity: 250,
        unit: 'g',
      ),
      uncertain: true,
    ),
  ],
  steps: [
    ImportedStep(text: 'Mehl und Wasser zu einem zähen Teig schlagen.'),
    ImportedStep(text: 'Mit dem Käse schichten.', uncertain: true),
  ],
);

/// Der ganze Weg durch die App. Läuft im Android-Emulator gegen die
/// Firebase-Emulatoren (`integration_test/app_test.dart`) und als Widget-Test
/// mit Fakes (`test/integration/walkthrough_test.dart`), damit falsche Finder
/// schon dort auffallen.
///
/// Die App muss auf Deutsch gestartet und abgemeldet sein.
class Walkthrough {
  Walkthrough(WidgetTester tester, this.backend, {required this.email})
    : robot = Robot(tester),
      _tester = tester;

  final WalkthroughBackend backend;
  final String email;
  final Robot robot;
  final WidgetTester _tester;
  final l10n = AppLocalizationsDe();

  static const _name = 'Erika';
  static const _pancakes = 'Pfannkuchen';
  static const _renamed = 'Pfannkuchen mit Apfel';
  static final _imported = walkthroughImport.title;

  Future<void> run() async {
    final steps = <(String, Future<void> Function())>[
      ('Registrieren', _register),
      ('E-Mail bestätigen', _confirm),
      ('Name', _enterName),
      ('Leerer Start', _emptyStart),
      ('Rezept anlegen', _create),
      ('Detailseite', _details),
      ('Kochmodus', _cook),
      ('KI-Import', _import),
      ('Suchen', _search),
      ('Filtern', _filter),
      ('Bearbeiten', _edit),
      ('Löschen und Rückgängig', _deleteAndUndo),
      ('Endgültig löschen', _deleteForGood),
      ('Dunkel', _dark),
      ('Abmelden', _signOut),
      ('Wieder anmelden', _signInAgain),
      ('Konto löschen', _deleteAccount),
    ];
    for (final (name, step) in steps) {
      robot.step = name;
      debugPrint('Durchlauf: $name');
      try {
        await step();
      } on Object catch (error) {
        debugPrint('Durchlauf gescheitert bei „$name“: $error');
        await backend.screenshot('99-fehler');
        rethrow;
      }
    }
  }

  Future<void> _shot(String name) async {
    await robot.pause();
    await backend.screenshot(name);
  }

  Finder _within(Type type, Finder finder) =>
      find.descendant(of: find.byType(type), matching: finder);

  Finder _band(String title) => _within(RecipeBand, find.text(title));

  Finder _choice(String label) => find.byWidgetPredicate(
    (widget) => widget is ChoicePill && widget.label == label,
    description: 'Auswahl „$label“',
  );

  Finder _profileRow(String label) => find.byWidgetPredicate(
    (widget) => widget is ProfileRow && widget.label == label,
    description: 'Profilzeile „$label“',
  );

  Finder _ingredient(int row, {required bool amount}) => find
      .descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is IngredientRow && widget.index == row,
          description: 'Zutat ${row + 1}',
        ),
        matching: find.byType(EditableText),
      )
      .at(amount ? 1 : 0);

  Finder _step(int row) => find.byWidgetPredicate(
    (widget) => widget is StepRow && widget.index == row,
    description: 'Schritt ${row + 1}',
  );

  Future<void> _register() async {
    await robot.see(robot.pillButton(l10n.authLogin));
    await _shot('01-anmelden');
    await robot.tapText(l10n.authRegisterPrompt);
    await robot.see(robot.pillButton(l10n.authRegister));
    await robot.gone(robot.pillButton(l10n.authLogin));
    await robot.enter(robot.pillField(l10n.authEmail), email);
    await robot.enter(robot.pillField(l10n.authPassword), walkthroughPassword);
    await _shot('02-konto-anlegen');
    await robot.tapButton(l10n.authRegister);
    await robot.seeText(l10n.authInboxTitle);
    await _shot('03-postfach');
  }

  Future<void> _confirm() async {
    await robot.tapButton(l10n.authVerifyDone);
    await robot.seeText(l10n.authStillUnverified);
    await backend.confirmEmail(email);
    await robot.tapButton(l10n.authVerifyDone);
    await robot.seeText(l10n.nameTitle);
  }

  Future<void> _enterName() async {
    await robot.enter(robot.pillField(l10n.nameLabel), _name);
    await _shot('04-name');
    await robot.tapButton(l10n.nameContinue);
    await robot.seeText(l10n.todayEmptyPlate);
  }

  Future<void> _emptyStart() async {
    await _shot('05-leer');
    await robot.openTab(l10n.navRecipes);
    await robot.seeText(l10n.recipesEmpty);
    await robot.tapButton(l10n.recipesEmptyAction);
    await robot.see(robot.pillButton(l10n.newWrite));
    await _shot('06-neu');
  }

  Future<void> _create() async {
    await robot.tapButton(l10n.newWrite);
    await robot.see(robot.pillButton(l10n.editorSave));

    // Ohne Angaben speichert der Editor nicht.
    await robot.tapButton(l10n.editorSave);
    await robot.seeText(l10n.editorMissing(3));

    await robot.tap(_within(EditorHeader, find.text(l10n.editorAddCover)));
    await robot.tapButton(l10n.editorPickPhoto);
    await robot.see(robot.iconButton(l10n.editorChangeCover));

    await robot.enter(robot.pillField(l10n.editorName), _pancakes);
    await robot.enter(robot.pillField(l10n.editorDescription), 'Schön dünn');
    for (var i = 0; i < 4; i++) {
      await robot.tapIcon(l10n.portionsMore);
    }
    await robot.seeText(l10n.portions(4));
    await robot.enter(robot.pillField(l10n.editorMinutes), '30');
    await robot.enter(_ingredient(0, amount: false), 'Mehl');
    await robot.enter(_ingredient(0, amount: true), '250 g');
    await robot.tapButton(l10n.editorIngredient);
    await robot.enter(_ingredient(1, amount: false), 'Milch');
    await robot.enter(_ingredient(1, amount: true), '500 ml');
    await robot.enter(_step(0), 'Mehl und Milch verrühren.');
    await robot.tapButton(l10n.editorStep);
    await robot.enter(_step(1), 'Jeden Pfannkuchen 3 Minuten backen.');
    await robot.tap(_choice(l10n.dietVegetarian));
    await robot.reveal(robot.pillField(l10n.editorName));
    await _shot('07-editor');
    await robot.tapButton(l10n.editorSave);

    await robot.see(robot.pillButton(l10n.recipeCookNow));
    await backend.expectStored(_pancakes, favorite: false, cover: true);
  }

  Future<void> _details() async {
    await _shot('08-rezept');
    await robot.reveal(find.text('250 g'));
    await robot.tapIcon(l10n.portionsLess);
    await robot.tapIcon(l10n.portionsLess);
    await robot.seeText(l10n.portions(2));
    await robot.seeText('125 g');
    await robot.seeText('250 ml');
    await _shot('09-zwei-portionen');
    await robot.tapIcon(l10n.recipeAddFavorite);
    await robot.see(robot.iconButton(l10n.recipeRemoveFavorite));
    await backend.expectStored(_pancakes, favorite: true, cover: true);
  }

  Future<void> _cook() async {
    await robot.tapButton(l10n.recipeCookNow);
    await robot.seeText(l10n.cookStep(1, 2));
    // Die gewählten Portionen gelten auch hier.
    await robot.seeText(l10n.cookFor(2));
    await robot.seeText('125 g Mehl');
    await _shot('10-kochen');
    await robot.tapButton(l10n.cookNext);
    await robot.seeText(l10n.cookStep(2, 2));
    await robot.tap(
      _within(TimerBar, find.text(l10n.cookTimerStartFor(l10n.minutes(3)))),
    );
    await robot.see(robot.iconButton(l10n.cookTimerStop));
    await _shot('11-timer');
    await robot.tapIcon(l10n.cookTimerStop);
    await robot.gone(robot.iconButton(l10n.cookTimerStop));
    await robot.tapButton(l10n.cookDone);
    await _leaveRecipe();
  }

  Future<void> _leaveRecipe() async {
    await robot.see(robot.pillButton(l10n.recipeCookNow));
    await robot.tapIcon(l10n.back);
    await robot.gone(robot.pillButton(l10n.recipeCookNow));
  }

  Future<void> _import() async {
    await robot.openTab(l10n.navNew);
    await robot.tapButton(l10n.newGallery);
    await robot.seeText(l10n.importPhotoTitle);
    await _shot('12-import');
    await robot.seeText(l10n.editorReviewTitle);
    await robot.seeText(l10n.editorReviewNotice);
    await _shot('13-pruefen');
    await robot.reveal(find.text(l10n.editorUncertain));
    // Wer die Zeile anfasst, hat sie geprüft.
    await robot.enter(_ingredient(1, amount: true), '300 g');
    await robot.tapButton(l10n.editorSave);
    await robot.see(robot.pillButton(l10n.recipeCookNow));
    await backend.expectStored(_imported, favorite: false, cover: false);
    await robot.reveal(find.text('300 g'));
    await _leaveRecipe();
  }

  Finder get _searchField =>
      _within(RecipeListHeader, find.byType(EditableText));

  Future<void> _search() async {
    await robot.openTab(l10n.navRecipes);
    await robot.see(_band(_pancakes));
    await robot.see(_band(_imported));
    await _shot('14-liste');
    // Nur eine Zutat passt, nicht der Titel.
    await robot.enter(_searchField, 'bergkäse');
    await robot.gone(_band(_pancakes));
    await robot.see(_band(_imported));
    await robot.enter(_searchField, 'Lasagne');
    await robot.seeText(l10n.recipesNoMatch('Lasagne'));
    await robot.tapIcon(l10n.recipesClearSearch);
    await robot.see(_band(_pancakes));
    await robot.see(_band(_imported));
  }

  Future<void> _filter() async {
    await robot.tapIcon(l10n.recipesFilter);
    await robot.tap(_within(RecipeFilterSheet, find.text(l10n.dietVegetarian)));
    await _shot('15-filter');
    await robot.tapButton(l10n.recipesFilterApply);
    await robot.gone(_band(_imported));
    await robot.see(_band(_pancakes));
    await robot.tapIcon(l10n.recipesFilterActive(1));
    await robot.tap(_within(RecipeFilterSheet, find.text(l10n.dietVegetarian)));
    await robot.tapButton(l10n.recipesFilterApply);
    await robot.see(_band(_imported));
  }

  Future<void> _edit() async {
    await robot.openTab(l10n.navFavorites);
    await robot.seeText(l10n.favoritesTitle);
    await _shot('16-favoriten');
    await robot.tapText(_pancakes);
    await robot.tapIcon(l10n.recipeMenu);
    await robot.tapButton(l10n.recipeEdit);
    await robot.seeText(l10n.editorEditTitle);
    await robot.enter(robot.pillField(l10n.editorName), _renamed);
    await robot.tapButton(l10n.editorSave);
    await robot.gone(robot.pillButton(l10n.editorSave));
    await robot.seeText(_renamed);
    await backend.expectStored(_renamed, favorite: true, cover: true);
    await backend.expectNotStored(_pancakes);
  }

  Future<void> _delete(String title) async {
    await robot.tapIcon(l10n.recipeMenu);
    await robot.tapButton(l10n.recipeDelete);
    await robot.seeText(l10n.recipeDeleteTitle(title));
    await robot.tapButton(l10n.recipeDeleteConfirm);
  }

  Future<void> _deleteAndUndo() async {
    await _delete(_renamed);
    // Das Angebot gilt nur 6 Sekunden, deshalb hier ohne Bildschirmfoto.
    await robot.tapQuickly(robot.pillButton(l10n.undo));
    await robot.see(_band(_renamed));
    await robot.gone(robot.pillButton(l10n.undo));
    await backend.expectStored(_renamed, favorite: true, cover: true);
  }

  Future<void> _deleteForGood() async {
    await robot.tap(_band(_imported));
    await _delete(_imported);
    await robot.seeText(l10n.recipesDeleted(_imported));
    await backend.screenshot('17-geloescht');
    await robot.gone(robot.pillButton(l10n.undo));
    await robot.see(_band(_renamed));
    expect(_band(_imported), findsNothing);
    await backend.expectNotStored(_imported);
  }

  Future<void> _dark() async {
    await robot.openTab(l10n.navProfile);
    await robot.seeText(_name);
    await _shot('18-profil');
    await robot.tap(_choice(l10n.profileDark));
    await robot.until(
      () =>
          Theme.of(_tester.element(_choice(l10n.profileDark))).brightness ==
          Brightness.dark,
      what: 'Das Aussehen wird nicht dunkel',
    );
    await _shot('19-profil-dunkel');
    await robot.openTab(l10n.navRecipes);
    await robot.see(_band(_renamed));
    await _shot('20-liste-dunkel');
  }

  Future<void> _signOut() async {
    await robot.openTab(l10n.navProfile);
    await robot.tap(_profileRow(l10n.profileSignOut));
    await robot.see(robot.pillButton(l10n.authLogin));
  }

  Future<void> _signIn() async {
    await robot.enter(robot.pillField(l10n.authEmail), email);
    await robot.enter(robot.pillField(l10n.authPassword), walkthroughPassword);
    await robot.tapButton(l10n.authLogin);
  }

  Future<void> _signInAgain() async {
    await _signIn();
    // Weder Bestätigung noch Name werden noch einmal verlangt.
    await robot.seeText(_renamed);
    await _shot('21-heute');
    await robot.openTab(l10n.navRecipes);
    await robot.see(_band(_renamed));
    await backend.expectDownloaded(_renamed);
  }

  Future<void> _deleteAccount() async {
    await robot.openTab(l10n.navProfile);
    await robot.tap(_profileRow(l10n.profileDeleteAccount));
    await robot.enter(
      robot.pillField(l10n.deleteAccountPassword),
      'falsches-passwort',
    );
    await robot.tapButton(l10n.profileDeleteAccount);
    await robot.seeText(l10n.authErrorPassword);
    await _shot('22-konto-loeschen');
    await robot.enter(
      robot.pillField(l10n.deleteAccountPassword),
      walkthroughPassword,
    );
    await robot.tapButton(l10n.profileDeleteAccount);
    await robot.see(robot.pillButton(l10n.authLogin));
    // Das Konto gibt es nicht mehr.
    await _signIn();
    await robot.seeText(l10n.authErrorCredentials);
  }
}
