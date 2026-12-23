import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_image_picking.dart';

const _photo = 'test/fixtures/images/kasa.jpg';

void main() {
  late FakeImagePicking picking;
  setUp(() => picking = FakeImagePicking());

  Future<AppHarness> pump(
    WidgetTester tester,
    String location, {
    Future<ImportedRecipe> Function(ImportSource source)? answer,
    double width = 390,
    double height = 844,
    double textScale = 1,
  }) => AppHarness.pump(
    tester,
    location: location,
    width: width,
    height: height,
    textScale: textScale,
    overrides: [imagePickingProvider.overrideWithValue(picking)],
    configure: (app) => app.imports.handler =
        answer ?? (_) => Completer<ImportedRecipe>().future,
  );

  Future<void> enterLink(WidgetTester tester, String link) async {
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.text('Rezept holen'));
    await tester.pumpAndSettle();
  }

  group('Neues Rezept', () {
    testWidgets('Foto machen führt über den Import in den Editor', (
      tester,
    ) async {
      picking.photo = _photo;
      final answer = Completer<ImportedRecipe>();
      final app = await pump(
        tester,
        Routes.newRecipe,
        answer: (_) => answer.future,
      );
      await tester.tap(find.text('Rezept abfotografieren'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.importPhoto);
      expect(find.text('Dein Rezept wird abgetippt'), findsOneWidget);
      expect(app.imports.sources, [
        const ImportSource.photos([_photo]),
      ]);

      answer.complete(const ImportedRecipe(title: 'Spätzle'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.createRecipe);
      expect(find.text('Rezept prüfen'), findsOneWidget);
      expect(find.text('Spätzle'), findsOneWidget);
    });

    testWidgets('abgebrochene Auswahl bleibt auf der Seite', (tester) async {
      final app = await pump(tester, Routes.newRecipe);
      await tester.tap(find.text('Bild aus der Galerie'));
      await tester.pumpAndSettle();
      expect(picking.calls, ['pickImages 5']);
      expect(app.location, Routes.newRecipe);
    });

    testWidgets('ohne Erlaubnis steht der Grund auf der Seite', (tester) async {
      picking.failure = const Failure.permission();
      await pump(tester, Routes.newRecipe);
      await tester.tap(find.text('Rezept abfotografieren'));
      await tester.pumpAndSettle();
      expect(find.textContaining('darf nicht auf Kamera'), findsOneWidget);
    });

    testWidgets('Link und Selbst schreiben öffnen ihre Seiten', (tester) async {
      final app = await pump(tester, Routes.newRecipe);
      await tester.tap(find.text('Link einfügen'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.importLink);
      await tester.tap(find.bySemanticsLabel('Zurück'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selbst schreiben'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.createRecipe);
    });
  });

  group('Foto-Import', () {
    testWidgets('ohne Foto öffnet sich die Kamera, Abbrechen geht zurück', (
      tester,
    ) async {
      final app = await pump(tester, Routes.newRecipe);
      unawaited(app.router.push(Routes.importPhoto));
      await tester.pumpAndSettle();
      expect(picking.calls, ['takePhoto']);
      expect(app.location, Routes.newRecipe);
    });

    testWidgets('von „Heute“ aus öffnet sich die Galerie', (tester) async {
      picking.galleryImages = [_photo];
      final app = await pump(tester, Routes.today);
      await tester.tap(find.text('Bild aus der Galerie'));
      await tester.pumpAndSettle();
      expect(picking.calls, ['pickImages 5']);
      expect(app.imports.sources, [
        const ImportSource.photos([_photo]),
      ]);
    });

    testWidgets('abgebrochene Galerie führt zurück zu „Heute“', (tester) async {
      final app = await pump(tester, Routes.today);
      await tester.tap(find.text('Bild aus der Galerie'));
      await tester.pumpAndSettle();
      expect(picking.calls, ['pickImages 5']);
      expect(app.location, Routes.today);
    });

    testWidgets('nach einem unlesbaren Foto geht auch die Galerie', (
      tester,
    ) async {
      picking
        ..photo = _photo
        ..galleryImages = [_photo];
      final app = await pump(
        tester,
        Routes.importPhoto,
        answer: (_) async =>
            throw const Failure.recipeImport(ImportFailureReason.noRecipe),
      );
      await tester.tap(find.text('Bild aus der Galerie'));
      await tester.pumpAndSettle();
      expect(picking.calls, ['takePhoto', 'pickImages 5']);
      expect(app.imports.sources, hasLength(2));
    });

    testWidgets('Abbrechen verwirft das späte Ergebnis', (tester) async {
      picking.photo = _photo;
      final answer = Completer<ImportedRecipe>();
      final app = await pump(
        tester,
        Routes.importPhoto,
        answer: (_) => answer.future,
      );
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.newRecipe);
      answer.complete(const ImportedRecipe(title: 'Zu spät'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.newRecipe);
      await tester.tap(find.text('Selbst schreiben'));
      await tester.pumpAndSettle();
      expect(find.text('Zu spät'), findsNothing);
    });

    for (final (failure, title, action) in const [
      (
        Failure.recipeImport(ImportFailureReason.noRecipe),
        'Das war nicht zu lesen',
        'Neues Foto machen',
      ),
      (
        Failure.recipeImport(ImportFailureReason.quotaExceeded),
        'Für heute ist Schluss',
        'Selbst schreiben',
      ),
      (
        Failure.recipeImport(ImportFailureReason.unavailable),
        'Die KI macht gerade Pause',
        'Noch mal versuchen',
      ),
      (Failure.network(), 'Dafür brauchst du Netz', 'Noch mal versuchen'),
      (Failure.permission(), 'Das hat nicht geklappt', 'Noch mal versuchen'),
    ]) {
      testWidgets('Fehler: $title', (tester) async {
        picking.photo = _photo;
        final app = await pump(
          tester,
          Routes.importPhoto,
          answer: (_) async => throw failure,
        );
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        if (action == 'Selbst schreiben') {
          expect(app.location, Routes.createRecipe);
        } else {
          expect(app.imports.sources, hasLength(2));
        }
      });
    }

    testWidgets('neues Foto abbrechen lässt den Fehler stehen', (tester) async {
      picking.photo = _photo;
      await pump(
        tester,
        Routes.importPhoto,
        answer: (_) async =>
            throw const Failure.recipeImport(ImportFailureReason.noRecipe),
      );
      picking.photo = null;
      await tester.tap(find.text('Neues Foto machen'));
      await tester.pumpAndSettle();
      expect(find.text('Das war nicht zu lesen'), findsOneWidget);
    });
  });

  group('Link-Import', () {
    testWidgets('das Feld behält Fokus und Text, wenn die Tastatur kommt', (
      tester,
    ) async {
      addTearDown(tester.view.resetViewInsets);
      await pump(tester, Routes.importLink);
      await tester.showKeyboard(find.byType(TextField));
      final field = tester.state(find.byType(EditableText));
      // Die Tastatur blendet den Teller hinter dem Formular aus.
      tester.view.viewInsets = FakeViewPadding(
        bottom: 336 * tester.view.devicePixelRatio,
      );
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(EditableText)), same(field));
      expect(tester.testTextInput.isVisible, isTrue);

      tester.testTextInput.enterText('beispiel.de/pizza');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(EditableText)), same(field));
      expect(find.text('beispiel.de/pizza'), findsOneWidget);
    });

    testWidgets('ein ungültiger Link wird erklärt', (tester) async {
      final app = await pump(tester, Routes.importLink);
      await enterLink(tester, 'pizza');
      expect(find.textContaining('kein gültiger Link'), findsOneWidget);
      expect(app.imports.sources, isEmpty);
      await tester.enterText(find.byType(TextField), 'pizza.de');
      await tester.pumpAndSettle();
      expect(find.textContaining('kein gültiger Link'), findsNothing);
    });

    testWidgets('fehlendes Schema und http werden zu https', (tester) async {
      final app = await pump(tester, Routes.importLink);
      await enterLink(tester, 'http://www.beispiel.de/pizza');
      expect(app.imports.sources, [
        ImportSource.link(Uri.parse('https://www.beispiel.de/pizza')),
      ]);
      expect(find.text('beispiel.de'), findsOneWidget);
      expect(find.text('Dein Rezept wird geholt'), findsOneWidget);
    });

    testWidgets('Link ändern behält die Eingabe', (tester) async {
      await pump(
        tester,
        Routes.importLink,
        answer: (_) async => throw const Failure.recipeImport(
          ImportFailureReason.pageUnreachable,
        ),
      );
      await enterLink(tester, 'beispiel.de/pizza');
      expect(find.text('Die Seite öffnet sich nicht'), findsOneWidget);
      await tester.tap(find.text('Link ändern'));
      await tester.pumpAndSettle();
      expect(find.text('beispiel.de/pizza'), findsOneWidget);
    });

    testWidgets('Screenshot auswählen wechselt zum Foto-Import', (
      tester,
    ) async {
      picking.galleryImages = [_photo];
      final app = await pump(
        tester,
        Routes.importLink,
        answer: (source) async => switch (source) {
          LinkSource() => throw const Failure.recipeImport(
            ImportFailureReason.noRecipe,
          ),
          PhotoSource() => const ImportedRecipe(title: 'Aus dem Screenshot'),
        },
      );
      await enterLink(tester, 'beispiel.de');
      expect(find.text('Hier steht kein Rezept'), findsOneWidget);
      await tester.tap(find.text('Screenshot auswählen'));
      await tester.pumpAndSettle();
      expect(app.location, Routes.createRecipe);
      expect(find.text('Aus dem Screenshot'), findsOneWidget);
    });
  });

  for (final location in [
    Routes.newRecipe,
    Routes.importPhoto,
    Routes.importLink,
  ]) {
    testWidgets('$location passt auf kleine Schirme mit großer Schrift', (
      tester,
    ) async {
      picking.photo = _photo;
      await pump(tester, location, width: 360, height: 640, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Fehlerseiten passen auf kleine Schirme mit großer Schrift', (
    tester,
  ) async {
    await pump(
      tester,
      Routes.importLink,
      width: 360,
      height: 640,
      textScale: 1.3,
      answer: (_) async =>
          throw const Failure.recipeImport(ImportFailureReason.noRecipe),
    );
    await tester.enterText(
      find.byType(TextField),
      'ein-sehr-langer-hostname-mit-vielen-teilen.beispiel.de',
    );
    await tester.ensureVisible(find.text('Rezept holen'));
    await tester.tap(find.text('Rezept holen'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Screenshot auswählen'));
  });
}
