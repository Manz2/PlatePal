import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/l10n/app_localizations_de.dart';

import '../../../helpers/fake_prefs.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/test_images.dart';

/// Abläufe mit dem echten Router: Die Screens navigieren nach dem Anmelden
/// nicht selbst.
void main() {
  final l10n = AppLocalizationsDe();
  const email = 'test@example.invalid';
  late FakeAuthRepository auth;
  late FakeUserProfileRepository profile;
  late GoRouter router;

  String location() =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> start(WidgetTester tester) async {
    auth = FakeAuthRepository();
    profile = FakeUserProfileRepository();
    tester.platformDispatcher
      ..localesTestValue = const [Locale('de')]
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    await preloadTestImages(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(FakePrefs()),
          authRepositoryProvider.overrideWithValue(auth),
          userProfileRepositoryProvider.overrideWithValue(profile),
          imageStoreProvider.overrideWithValue(FakeImageStore()),
          recipesRepositoryProvider.overrideWithValue(FakeRecipesRepository()),
        ],
        child: Consumer(
          builder: (_, ref, _) =>
              PlatePalApp(router: router = ref.watch(routerProvider)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final finder = find.text(label).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byType(EditableText).at(0), email);
    await tester.enterText(find.byType(EditableText).at(1), 'geheim1');
  }

  testWidgets('Anmelden ohne Namen führt über die Namensseite in die App', (
    tester,
  ) async {
    await start(tester);
    expect(location(), Routes.login);
    await fill(tester);
    await tap(tester, l10n.authLogin);
    expect(location(), Routes.name);

    await tester.enterText(find.byType(EditableText), 'Erik');
    await tap(tester, l10n.nameContinue);
    expect(location(), Routes.today);
  });

  testWidgets('Registrieren führt zur Bestätigung und nach ihr weiter', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, l10n.authRegisterPrompt);
    await fill(tester);
    await tap(tester, l10n.authRegister);
    expect(location(), Routes.verifyEmail);
    expect(find.text(l10n.authVerifyDone), findsOneWidget);
    expect(find.text(l10n.authVerifyLater), findsNothing);

    auth.user.value = const AuthUser(uid: 'uid', emailVerified: true);
    await tester.pumpAndSettle();
    expect(location(), Routes.name);
  });

  testWidgets('„Später“ lässt ein Bestandskonto weiter', (tester) async {
    await start(tester);
    profile.profile.value = null;
    auth.user.value = const AuthUser(uid: 'uid', emailVerified: false);
    await tester.pumpAndSettle();
    expect(location(), Routes.verifyEmail);

    await tap(tester, l10n.authVerifyLater);
    expect(location(), Routes.name);
  });
}
