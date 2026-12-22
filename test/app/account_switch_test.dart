import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/config/update_required.dart';
import 'package:platepal/core/device/alarm_signal.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/cooking/application/checked_ingredients.dart';
import 'package:platepal/features/cooking/application/cooking_timer_notifier.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipes/application/recipe_actions.dart';
import 'package:platepal/features/recipes/application/recipe_providers.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';
import 'package:platepal/features/settings/application/name_submission.dart';
import 'package:platepal/features/settings/application/profile_actions.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import '../features/cooking/recording_alarm.dart';
import '../helpers/fake_prefs.dart';
import '../helpers/fakes.dart';
import '../helpers/sample_recipes.dart';

/// Server, der auf nichts antwortet, bis [confirm] endet.
class _SlowRecipes extends FakeRecipesRepository {
  final confirm = Completer<void>();

  @override
  Stream<List<Recipe>> watchAll() => StreamController<List<Recipe>>().stream;

  @override
  Future<void> setFavorite(String id, {required bool isFavorite}) =>
      confirm.future;
}

class _SlowProfile extends FakeUserProfileRepository {
  final confirm = Completer<void>();

  @override
  Stream<UserProfile?> watch() => StreamController<UserProfile?>().stream;

  @override
  Future<void> setDisplayName(String name) => confirm.future;
}

void main() {
  late FakeAuthRepository auth;

  ProviderContainer start(List<Override> overrides) {
    auth = FakeAuthRepository(const AuthUser(uid: 'a', emailVerified: true));
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        sharedPreferencesProvider.overrideWithValue(FakePrefs()),
        updateRequiredProvider.overrideWith((ref) => false),
        ...overrides,
      ],
    );
    // Die App beobachtet die UID immer (Crashlytics, Uploads).
    return container..listen(currentUidProvider, (_, _) {});
  }

  /// Abmelden und als anderes Konto anmelden, ohne dass ein Screen zuhört.
  Future<void> switchAccount() async {
    auth.user.value = null;
    await pumpEventQueue();
    auth.user.value = const AuthUser(uid: 'b', emailVerified: true);
    await pumpEventQueue();
  }

  test('ein anderes Konto sieht nie die alten Rezepte', () async {
    final container = start([
      recipesRepositoryProvider.overrideWith(
        (ref) => switch (ref.watch(currentUidProvider)) {
          'a' => FakeRecipesRepository(sampleRecipes),
          null => null,
          _ => _SlowRecipes(),
        },
      ),
    ]);
    final screen = container.listen(recipesProvider, (_, _) {});
    await pumpEventQueue();
    expect(screen.read().value, sampleRecipes);
    // Haken bleiben für die Sitzung und dürfen die Rezepte nicht festhalten.
    container.read(checkedIngredientsProvider('pizza').notifier).toggle(0);
    expect(container.read(checkedIngredientsProvider('pizza')), {0});
    screen.close();

    await switchAccount();
    final next = container.listen(recipesProvider, (_, _) {});
    expect(next.read().value, isNull);
    await pumpEventQueue();
    expect(next.read().value, isNull);
    expect(next.read().isLoading, isTrue);
    expect(container.read(checkedIngredientsProvider('pizza')), isEmpty);
  });

  test('der Timer des alten Kontos klingelt nicht mehr', () async {
    final alarm = RecordingAlarm();
    final container = start([alarmSignalProvider.overrideWithValue(alarm)]);
    await pumpEventQueue();
    container
        .read(cookingTimerProvider.notifier)
        .start(const Duration(milliseconds: 50));

    await switchAccount();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(alarm.starts, 0);
    expect(container.read(cookingTimerProvider), isNull);
  });

  test('ein anderes Konto übernimmt nie das alte Profil', () async {
    final container = start([
      userProfileRepositoryProvider.overrideWith(
        (ref) => switch (ref.watch(currentUidProvider)) {
          'a' => FakeUserProfileRepository(
            const UserProfile(displayName: 'Erik'),
          ),
          null => null,
          _ => _SlowProfile(),
        },
      ),
    ]);
    final gate = container.listen(appGateProvider, (_, _) {});
    await pumpEventQueue();
    expect(gate.read(), AppGate.app);

    await switchAccount();
    expect(container.read(userProfileProvider).value, isNull);
    expect(gate.read(), AppGate.splash);
  });

  test('ein später Fehler des alten Kontos trifft das neue nicht', () async {
    final recipes = _SlowRecipes();
    final profile = _SlowProfile();
    final container = start([
      recipesRepositoryProvider.overrideWithValue(recipes),
      userProfileRepositoryProvider.overrideWithValue(profile),
    ]);
    await pumpEventQueue();
    expect(container.read(currentUidProvider), 'a');
    container
        .read(recipeActionsProvider.notifier)
        .setFavorite('x', isFavorite: true);
    container.read(profileActionsProvider.notifier).rename('Erik');
    container.read(nameSubmissionProvider.notifier).submit('Erik');

    await switchAccount();
    container
      ..read(recipeActionsProvider)
      ..read(profileActionsProvider)
      ..read(nameSubmissionProvider);
    recipes.confirm.completeError(const Failure.permission());
    profile.confirm.completeError(const Failure.permission());
    await pumpEventQueue();
    expect(container.read(recipeActionsProvider).failure, isNull);
    expect(container.read(profileActionsProvider).problem, isNull);
    expect(container.read(nameSubmissionProvider), isNull);
  });

  test('ein Import-Ergebnis gehört nur zu seinem Konto', () async {
    final container = start([]);
    await pumpEventQueue();
    container
        .read(importResultProvider.notifier)
        .set(const ImportedRecipe(title: 'Käsespätzle'));

    await switchAccount();
    expect(container.read(importResultProvider), isNull);
  });
}
