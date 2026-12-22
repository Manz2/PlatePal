import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/config/update_required.dart';
import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/settings/application/account_actions.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import '../helpers/fake_prefs.dart';
import '../helpers/fakes.dart';
import '../helpers/sample_recipes.dart';
import '../helpers/test_images.dart';

class _Session implements FirestoreSession {
  @override
  Future<void> waitForPendingWrites() async {}

  @override
  Future<void> clearLocalCache() async {}
}

/// Der Server hat noch nicht geantwortet.
class _LoadingRecipes extends FakeRecipesRepository {
  @override
  Stream<List<Recipe>> watchAll() => StreamController<List<Recipe>>().stream;
}

/// Die echte App mit Weiche und Router, Fakes statt Firebase.
void main() {
  late FakeAuthRepository auth;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    auth = FakeAuthRepository(const AuthUser(uid: 'a', emailVerified: true));
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        sharedPreferencesProvider.overrideWithValue(FakePrefs()),
        updateRequiredProvider.overrideWith((ref) => false),
        firestoreSessionProvider.overrideWithValue(_Session()),
        imageStoreProvider.overrideWithValue(FakeImageStore()),
        recipesRepositoryProvider.overrideWith(
          (ref) => switch (ref.watch(currentUidProvider)) {
            'a' => FakeRecipesRepository(sampleRecipes),
            null => null,
            _ => _LoadingRecipes(),
          },
        ),
        userProfileRepositoryProvider.overrideWith(
          (ref) => ref.watch(currentUidProvider) == null
              ? null
              : FakeUserProfileRepository(
                  const UserProfile(displayName: 'Erik'),
                ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await preloadTestImages(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, _) =>
              PlatePalApp(router: ref.watch(routerProvider)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location() => container.read(routerProvider).state.matchedLocation;

  testWidgets('nach dem Kontowechsel sind die alten Rezepte weg', (
    tester,
  ) async {
    await pump(tester);
    container.read(routerProvider).go(Routes.recipes);
    await tester.pumpAndSettle();
    expect(find.text(sampleRecipes[1].title), findsOneWidget);
    container.read(routerProvider).go(Routes.profile);
    await tester.pumpAndSettle();
    unawaited(container.read(accountActionsProvider.notifier).signOut());
    await tester.pumpAndSettle();
    expect(location(), Routes.login);

    auth.user.value = const AuthUser(uid: 'b', emailVerified: true);
    await tester.pumpAndSettle();
    expect(location(), Routes.today);
    expect(container.read(recipesProvider).value, isNull);
    container.read(routerProvider).go(Routes.recipes);
    await tester.pumpAndSettle();
    for (final recipe in sampleRecipes) {
      expect(find.text(recipe.title), findsNothing);
    }
  });

  testWidgets('endet die Sitzung, verschwinden auch geöffnete Seiten', (
    tester,
  ) async {
    await pump(tester);
    unawaited(container.read(routerProvider).push(Routes.recipe('pizza')));
    await tester.pumpAndSettle();
    expect(find.text(samplePizza.title), findsOneWidget);
    auth.user.value = null;
    await tester.pumpAndSettle();
    expect(location(), Routes.login);
    expect(find.text(samplePizza.title), findsNothing);
  });
}
