import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import 'fake_prefs.dart';
import 'fakes.dart';
import 'test_images.dart';

/// Startet die echte App mit Fakes statt Firebase auf einem iPhone-großen
/// Schirm (390 × 844) und einem angemeldeten Konto.
///
/// ```dart
/// final app = await AppHarness.pump(tester, location: Routes.recipes);
/// await app.screenshot('rezepte');
/// ```
class AppHarness {
  AppHarness._(this.tester, this.router, this.recipes);

  final WidgetTester tester;
  final GoRouter router;
  final FakeRecipesRepository recipes;
  final images = FakeImageStore();
  final prefs = FakePrefs();
  final auth = FakeAuthRepository(
    const AuthUser(uid: 'uid', emailVerified: true),
  );
  final profile = FakeUserProfileRepository(
    const UserProfile(displayName: 'Erik'),
  );
  final imports = FakeRecipeImportRepository(
    (_) async => const ImportedRecipe(title: 'Import'),
  );

  /// Pfad der sichtbaren Seite.
  String get location => router.state.matchedLocation;

  /// [height] vergrößert den Schirm, damit lange Seiten ganz aufs Bild passen.
  /// [configure] stellt die Fakes vor dem ersten Frame ein.
  static Future<AppHarness> pump(
    WidgetTester tester, {
    required String location,
    List<Recipe> recipes = const [],
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('de'),
    double width = 390,
    double height = 844,
    double textScale = 1,
    List<Override> overrides = const [],
    void Function(AppHarness app)? configure,
    bool settle = true,
  }) async {
    final view = tester.view
      ..devicePixelRatio = 2
      ..physicalSize = Size(width * 2, height * 2)
      ..padding = const FakeViewPadding(top: 94, bottom: 40)
      ..viewPadding = const FakeViewPadding(top: 94, bottom: 40);
    addTearDown(view.reset);
    final dispatcher = tester.platformDispatcher
      ..platformBrightnessTestValue = brightness
      ..localesTestValue = [locale]
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(dispatcher.clearAllTestValues);

    final router = GoRouter(initialLocation: location, routes: appRoutes());
    addTearDown(router.dispose);
    final app = AppHarness._(tester, router, FakeRecipesRepository(recipes));
    configure?.call(app);

    await preloadTestImages(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(app.prefs),
          authRepositoryProvider.overrideWithValue(app.auth),
          imageStoreProvider.overrideWithValue(app.images),
          recipesRepositoryProvider.overrideWithValue(app.recipes),
          userProfileRepositoryProvider.overrideWithValue(app.profile),
          recipeImportRepositoryProvider.overrideWithValue(app.imports),
          ...overrides,
        ],
        // Wie in `App`: Die UID ist immer beobachtet, auch zwischen Seiten.
        child: Consumer(
          builder: (_, ref, child) {
            ref.watch(currentUidProvider);
            return child!;
          },
          child: PlatePalApp(router: router),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
    return app;
  }

  /// Vergleicht den ganzen Schirm mit `goldens/<name>.png` neben dem Test.
  /// Neu aufnehmen: `flutter test --update-goldens <datei>`.
  Future<void> screenshot(String name) => expectLater(
    find.byType(PlatePalApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}
