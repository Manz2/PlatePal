@Tags(['golden'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/features/settings/application/account_actions.dart';
import 'package:platepal/features/settings/application/app_version.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import '../../../helpers/app_harness.dart';
import '../fakes.dart';

void main() {
  Future<AppHarness> pump(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('de'),
    double height = 960,
    FakeFirestoreSession? session,
    void Function(AppHarness app)? configure,
  }) => AppHarness.pump(
    tester,
    location: Routes.profile,
    brightness: brightness,
    locale: locale,
    height: height,
    configure: configure,
    overrides: [
      firestoreSessionProvider.overrideWithValue(
        session ?? FakeFirestoreSession(),
      ),
      appVersionProvider.overrideWith((ref) => '3.0.0'),
      signOutSyncTimeoutProvider.overrideWithValue(const Duration(seconds: 1)),
    ],
  );

  testWidgets('Profil hell', (tester) async {
    final app = await pump(tester);
    await app.screenshot('profil');
  });

  testWidgets('Profil dunkel', (tester) async {
    final app = await pump(
      tester,
      brightness: Brightness.dark,
      configure: (app) => app.prefs.values['device.appearance'] = 'dark',
    );
    await app.screenshot('profil_dunkel');
  });

  testWidgets('Profil englisch', (tester) async {
    final app = await pump(tester, locale: const Locale('en'));
    await app.screenshot('profil_englisch');
  });

  testWidgets('Profil mit Bild', (tester) async {
    final app = await pump(
      tester,
      configure: (app) => app.profile.profile.value = const UserProfile(
        displayName: 'Erik',
        photoPath: 'bowl.jpg',
      ),
    );
    await app.screenshot('profil_mit_bild');
  });

  for (final brightness in Brightness.values) {
    final suffix = brightness == Brightness.dark ? '_dunkel' : '';

    Future<AppHarness> open(
      WidgetTester tester,
      Finder finder, {
      FakeFirestoreSession? session,
      void Function(AppHarness app)? configure,
    }) async {
      final app = await pump(
        tester,
        brightness: brightness,
        height: 844,
        session: session,
        configure: configure,
      );
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('Sprache ${brightness.name}', (tester) async {
      final app = await open(
        tester,
        find.text('Sprache'),
        configure: (app) => app.prefs.values['device.language'] = 'de',
      );
      await app.screenshot('sprache$suffix');
    });

    testWidgets('Account löschen ${brightness.name}', (tester) async {
      final app = await open(tester, find.text('Account löschen'));
      await app.screenshot('konto_loeschen$suffix');
    });

    testWidgets('Bild ändern ${brightness.name}', (tester) async {
      final app = await open(
        tester,
        find.bySemanticsLabel('Profilbild ändern'),
        configure: (app) => app.profile.profile.value = const UserProfile(
          displayName: 'Erik',
          photoPath: 'bowl.jpg',
        ),
      );
      await app.screenshot('profilbild_blatt$suffix');
    });

    testWidgets('Name ändern ${brightness.name}', (tester) async {
      final app = await open(tester, find.text('Erik'));
      await app.screenshot('name_blatt$suffix');
    });
  }

  testWidgets('Account löschen mit falschem Passwort', (tester) async {
    final app = await pump(tester, height: 844);
    await tester.ensureVisible(find.text('Account löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account löschen'));
    await tester.pumpAndSettle();
    app.auth.error = const Failure.auth('wrong-password');
    await tester.enterText(find.byType(TextField), 'geheim');
    await tester.tap(find.text('Account löschen').last);
    await tester.pumpAndSettle();
    await app.screenshot('konto_loeschen_fehler');
  });

  testWidgets('offene Änderungen beim Abmelden', (tester) async {
    final app = await pump(
      tester,
      height: 844,
      session: FakeFirestoreSession()..pending = Completer<void>().future,
    );
    await tester.ensureVisible(find.text('Abmelden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abmelden'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await app.screenshot('abmelden_offen');
  });
}
