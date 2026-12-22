import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/crashlytics_user.dart';
import 'package:platepal/core/config/update_required.dart';
import 'package:platepal/core/device/screen_wakelock.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/settings/application/app_version.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';

import '../../integration_test/support/walkthrough.dart';
import '../features/settings/fakes.dart';
import '../helpers/fake_image_picking.dart';
import '../helpers/fake_prefs.dart';
import '../helpers/fakes.dart';
import '../helpers/test_images.dart';

/// Derselbe Durchlauf wie im Emulator, aber mit Fakes. Prüft Finder und
/// Reihenfolge, damit der lange CI-Lauf nicht daran scheitert.
void main() {
  for (final (name, size, animations) in const [
    ('Handy ohne Animationen', Size(393, 852), false),
    ('kleines Handy mit Animationen', Size(360, 640), true),
  ]) {
    testWidgets('Durchlauf mit Fakes: $name', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = size * 2
        ..padding = const FakeViewPadding(top: 48, bottom: 48)
        ..viewPadding = const FakeViewPadding(top: 48, bottom: 48);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: !animations);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final backend = _FakeBackend();
      final prefs = FakePrefs();
      await prefs.setString(DeviceSettingsKeys.language, AppLanguage.de.name);
      await preloadTestImages(tester);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            crashlyticsUserSyncProvider.overrideWith((ref) {}),
            updateRequiredProvider.overrideWith((ref) async => false),
            appVersionProvider.overrideWith((ref) async => '3.0.0'),
            setScreenWakelockProvider.overrideWithValue(
              ({required enabled}) async {},
            ),
            firestoreSessionProvider.overrideWithValue(FakeFirestoreSession()),
            authRepositoryProvider.overrideWithValue(backend.auth),
            userProfileRepositoryProvider.overrideWithValue(
              FakeUserProfileRepository(),
            ),
            recipesRepositoryProvider.overrideWithValue(backend.recipes),
            imageStoreProvider.overrideWithValue(FakeImageStore()),
            imagePickingProvider.overrideWithValue(
              FakeImagePicking()
                ..galleryImage = 'test/fixtures/images/pfannkuchen.jpg'
                ..galleryImages = ['test/fixtures/images/kasa.jpg'],
            ),
            recipeImportRepositoryProvider.overrideWithValue(
              FakeRecipeImportRepository(
                (_) => Future.delayed(
                  const Duration(seconds: 2),
                  () => walkthroughImport,
                ),
              ),
            ),
          ],
          child: const App(),
        ),
      );

      await Walkthrough(tester, backend, email: 'test@example.test').run();
      expect(backend.screenshots, hasLength(22));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}

class _FakeBackend implements WalkthroughBackend {
  final auth = _Auth();
  final recipes = FakeRecipesRepository();
  final screenshots = <String>{};

  @override
  Future<void> confirmEmail(String email) async => auth.confirmed = true;

  @override
  Future<void> expectStored(
    String title, {
    required bool favorite,
    required bool cover,
  }) async {
    final stored = recipes.recipes.value.where((it) => it.title == title);
    expect(stored, hasLength(1), reason: title);
    expect(stored.single.isFavorite, favorite);
    expect(stored.single.cover != null, cover);
  }

  @override
  Future<void> expectNotStored(String title) async =>
      expect(recipes.recipes.value.where((it) => it.title == title), isEmpty);

  @override
  Future<void> expectDownloaded(String title) async {}

  @override
  Future<void> screenshot(String name) async =>
      expect(screenshots.add(name), isTrue, reason: 'Name doppelt: $name');
}

/// Ein Konto wie auf dem Server: Bestätigung, Passwort und Löschen zählen.
class _Auth extends FakeAuthRepository {
  var confirmed = false;
  var _deleted = false;

  void _check(String password) {
    if (_deleted) throw const Failure.auth('user-not-found');
    if (password != walkthroughPassword) {
      throw const Failure.auth('wrong-password');
    }
  }

  @override
  Future<bool> reloadUser(String uid) async {
    if (confirmed && user.value?.emailVerified == false) {
      user.value = AuthUser(uid: uid, emailVerified: true);
    }
    return confirmed;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    _check(password);
    await super.signIn(email: email, password: password);
  }

  @override
  Future<void> reauthenticate({
    required String uid,
    required String password,
  }) async => _check(password);

  @override
  Future<void> deleteAccount(String uid) async {
    _deleted = true;
    await super.deleteAccount(uid);
  }
}
