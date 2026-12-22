import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/settings/application/account_actions.dart';
import 'package:platepal/features/settings/application/app_version.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_image_picking.dart';
import '../../../helpers/fake_prefs.dart';
import '../../../helpers/fakes.dart';
import '../fakes.dart';

void main() {
  late FakeFirestoreSession session;
  late FakeImagePicking picking;

  setUp(() {
    session = FakeFirestoreSession();
    picking = FakeImagePicking()
      ..photo = 'bowl.jpg'
      ..galleryImage = 'bowl.jpg';
  });

  Future<AppHarness> pump(
    WidgetTester tester, {
    double width = 390,
    double height = 1100,
    double textScale = 1,
    Locale locale = const Locale('de'),
    void Function(AppHarness app)? configure,
    bool settle = true,
  }) => AppHarness.pump(
    tester,
    location: Routes.profile,
    width: width,
    height: height,
    textScale: textScale,
    locale: locale,
    configure: configure,
    settle: settle,
    overrides: [
      firestoreSessionProvider.overrideWithValue(session),
      imagePickingProvider.overrideWithValue(picking),
      appVersionProvider.overrideWith((ref) => '3.0.0'),
      signOutSyncTimeoutProvider.overrideWithValue(const Duration(seconds: 1)),
    ],
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('zeigt Name, Anfangsbuchstaben und Version', (tester) async {
    await pump(tester);

    expect(find.text('Erik'), findsOneWidget);
    expect(find.text('E'), findsOneWidget);
    expect(find.text('Version 3.0.0'), findsOneWidget);
  });

  testWidgets('ohne Profil steht Lädt da, die Einstellungen gehen', (
    tester,
  ) async {
    await pump(tester, configure: (app) => app.profile.profile.value = null);

    expect(find.text('Lädt'), findsOneWidget);
    expect(find.text('Schriftgröße'), findsOneWidget);
  });

  testWidgets('ein Ladefehler steht unter dem Kopf', (tester) async {
    final app = await pump(tester);

    app.profile.profile.addError(const Failure.network());
    await tester.pumpAndSettle();

    expect(
      find.text('Kein Netz. Prüf die Verbindung und versuch es noch mal.'),
      findsOneWidget,
    );
  });

  testWidgets('den Namen antippen und ändern', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Erik'));
    expect(find.text('Name ändern'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  ');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Gib einen Namen ein.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'x' * 80);
    await tap(tester, find.text('Speichern'));

    expect(app.profile.profile.value?.displayName, 'x' * 60);
    expect(find.text('Name ändern'), findsNothing);
  });

  testWidgets('Bild aus der Galerie setzen und wieder entfernen', (
    tester,
  ) async {
    final app = await pump(tester);

    await tap(tester, find.bySemanticsLabel('Profilbild ändern'));
    expect(find.text('Profilbild entfernen'), findsNothing);
    await tap(tester, find.text('Aus der Galerie'));
    expect(picking.calls, ['pickImage']);
    expect(app.profile.profile.value?.photoPath, 'bowl.jpg');
    expect(find.text('E'), findsNothing);

    await tap(tester, find.bySemanticsLabel('Profilbild ändern'));
    await tap(tester, find.text('Profilbild entfernen'));
    expect(find.text('E'), findsOneWidget);
  });

  testWidgets('ein Fehler beim Foto steht beim Bild', (tester) async {
    await pump(tester);
    picking.failure = const Failure.permission();

    await tap(tester, find.bySemanticsLabel('Profilbild ändern'));
    await tap(tester, find.text('Foto machen'));

    expect(find.text('Das Bild konnte nicht übernommen werden.'), findsOne);
  });

  testWidgets('der Regler speichert erst beim Loslassen', (tester) async {
    final app = await pump(tester);
    double sample() => tester
        .widget<Text>(find.text('So groß stehen deine Rezepte da.'))
        .style!
        .fontSize!;
    expect(sample(), 22);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(200, 0));
    await tester.pump();

    expect(sample(), 30);
    expect(app.prefs.values[DeviceSettingsKeys.recipeFontSize], isNull);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(app.prefs.values[DeviceSettingsKeys.recipeFontSize], 30);
    expect(sample(), 30);
  });

  testWidgets('Aussehen wählen', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Dunkel'));

    expect(app.prefs.values[DeviceSettingsKeys.appearance], 'dark');
  });

  testWidgets('Sprache im Blatt wählen', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Sprache'));
    expect(find.text('Deutsch'), findsOneWidget);
    await tap(tester, find.text('English'));

    expect(app.prefs.values[DeviceSettingsKeys.language], 'en');
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('Abmelden leert das Gerät', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Abmelden'));

    expect(app.auth.calls, ['signOut']);
    expect(app.images.cleared, isTrue);
    expect(session.log, ['clear']);
  });

  testWidgets('offene Änderungen fragen nach, Abbrechen bleibt angemeldet', (
    tester,
  ) async {
    session.pending = Completer<void>().future;
    final app = await pump(tester);

    await tester.tap(find.text('Abmelden'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Trotzdem abmelden?'), findsOneWidget);

    await tap(tester, find.text('Angemeldet bleiben'));
    expect(app.auth.calls, isEmpty);

    await tester.tap(find.text('Abmelden'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Trotzdem abmelden'));
    expect(app.auth.calls, ['signOut']);
  });

  testWidgets('ein Fehler beim Abmelden steht darunter', (tester) async {
    final app = await pump(tester);
    app.auth.error = const Failure.network();

    await tap(tester, find.text('Abmelden'));

    expect(
      find.text('Kein Netz. Prüf die Verbindung und versuch es noch mal.'),
      findsOneWidget,
    );
  });

  testWidgets('Account löschen verlangt das Passwort', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Account löschen'));
    await tap(tester, find.text('Account löschen').last);
    expect(find.text('Gib dein Passwort ein.'), findsOneWidget);
    expect(app.auth.calls, isEmpty);

    app.auth.error = const Failure.auth('wrong-password');
    await tester.enterText(find.byType(TextField), 'falsch');
    await tap(tester, find.text('Account löschen').last);
    expect(
      find.text('Das Passwort stimmt nicht. Versuch es noch mal.'),
      findsOneWidget,
    );
    expect(app.auth.calls, ['reauthenticate']);

    app.auth
      ..error = null
      ..calls.clear();
    await tap(tester, find.text('Account löschen').last);
    expect(app.auth.calls, ['reauthenticate', 'deleteAccount']);
  });

  testWidgets('Behalten schließt das Blatt', (tester) async {
    final app = await pump(tester);

    await tap(tester, find.text('Account löschen'));
    await tap(tester, find.text('Behalten'));

    expect(find.text('Account wirklich löschen?'), findsNothing);
    expect(app.auth.calls, isEmpty);
  });

  testWidgets('Lizenzen öffnen', (tester) async {
    await pump(tester);

    await tap(tester, find.text('Lizenzen'));

    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('kleines Handy mit großer Schrift läuft nicht über', (
    tester,
  ) async {
    await pump(
      tester,
      width: 360,
      height: 640,
      textScale: 1.3,
      configure: (app) => app.profile.profile.value = const UserProfile(
        displayName: 'Familie Mustermann-Beispielhausen',
      ),
    );
    expect(tester.takeException(), isNull);

    for (final label in ['Sprache', 'Account löschen']) {
      await tap(tester, find.text(label));
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    await tap(tester, find.bySemanticsLabel('Profilbild ändern'));
    expect(tester.takeException(), isNull);
  });

  group('mit dem echten Router', () {
    Future<FakeAuthRepository> start(WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(780, 2200);
      addTearDown(tester.view.reset);
      tester.platformDispatcher
        ..localesTestValue = const [Locale('de')]
        ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        );
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final auth = FakeAuthRepository(
        const AuthUser(uid: 'uid', emailVerified: true),
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(FakePrefs()),
            authRepositoryProvider.overrideWithValue(auth),
            imageStoreProvider.overrideWithValue(FakeImageStore()),
            recipesRepositoryProvider.overrideWithValue(
              FakeRecipesRepository(),
            ),
            userProfileRepositoryProvider.overrideWithValue(
              FakeUserProfileRepository(const UserProfile(displayName: 'Erik')),
            ),
            firestoreSessionProvider.overrideWithValue(session),
            appVersionProvider.overrideWith((ref) => '3.0.0'),
          ],
          child: Consumer(
            builder: (_, ref, _) =>
                PlatePalApp(router: ref.watch(routerProvider)),
          ),
        ),
      );
      // Der Start zeigt eine Endlos-Animation, deshalb nicht sofort settlen.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Profil'));
      return auth;
    }

    String location(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(PlatePalApp)))
            .read(routerProvider)
            .state
            .matchedLocation;

    testWidgets('nach dem Abmelden kommt die Anmeldung', (tester) async {
      await start(tester);
      final visited = <String>[];
      final router = ProviderScope.containerOf(
        tester.element(find.byType(PlatePalApp)),
      ).read(routerProvider);
      router.routerDelegate.addListener(
        () => visited.add(router.state.matchedLocation),
      );

      await tap(tester, find.text('Abmelden'));

      expect(location(tester), Routes.login);
      expect(visited, isNot(contains(Routes.name)));
    });

    testWidgets('nach dem Löschen verschwindet auch das Blatt', (tester) async {
      await start(tester);

      await tap(tester, find.text('Account löschen'));
      await tester.enterText(find.byType(TextField), 'geheim');
      await tap(tester, find.text('Account löschen').last);

      expect(location(tester), Routes.login);
      expect(find.text('Account wirklich löschen?'), findsNothing);
    });
  });
}
