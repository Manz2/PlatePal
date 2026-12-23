import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/config/update_required.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/application/email_verification.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/password_reset_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/cooking/presentation/cooking_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/recipe_import/presentation/link_import_screen.dart';
import '../features/recipe_import/presentation/new_recipe_screen.dart';
import '../features/recipe_import/presentation/photo_import_screen.dart';
import '../features/recipes/presentation/recipe_details_screen.dart';
import '../features/recipes/presentation/recipe_editor_screen.dart';
import '../features/recipes/presentation/recipe_photos_screen.dart';
import '../features/recipes/presentation/recipes_screen.dart';
import '../features/settings/application/user_profile_providers.dart';
import '../features/settings/presentation/name_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/today/presentation/today_screen.dart';
import 'app_shell.dart';
import 'routes.dart';
import 'splash_screen.dart';
import 'update_required_screen.dart';

export 'routes.dart';

part 'router.g.dart';

/// Wohin der Zustand des Kontos führt.
enum AppGate {
  updateRequired,
  splash,
  signedOut,
  registering,
  verifyEmail,
  name,
  app,
}

/// Fasst Mindestversion, Anmeldung, Bestätigung und Profil zu einer Entscheidung zusammen.
@Riverpod(keepAlive: true)
AppGate appGate(Ref ref) {
  // Solange die Antwort fehlt oder ausbleibt, geht es normal weiter.
  if (ref.watch(updateRequiredProvider).value ?? false) {
    return AppGate.updateRequired;
  }
  switch (ref.watch(authDestinationProvider)) {
    case AuthDestination.loading:
      return AppGate.splash;
    case AuthDestination.signedOut:
      return AppGate.signedOut;
    case AuthDestination.registering:
      return AppGate.registering;
    case AuthDestination.verifyRequired || AuthDestination.verifyOptional:
      return AppGate.verifyEmail;
    case AuthDestination.verifyPrompted || AuthDestination.home:
      // Beim Abmelden liefert das Profil `null`; das führt nicht zum Namen.
      if (ref.watch(sessionClosingProvider)) return AppGate.app;
      final profile = ref.watch(userProfileProvider);
      // Ohne Netz und ohne Cache darf das Profil die App nicht sperren.
      if (profile.hasError) return AppGate.app;
      if (!profile.hasValue) return AppGate.splash;
      if (profile.value != null) return AppGate.app;
      // Ein altes `null` zählt nicht, solange neu geladen wird.
      return profile.isLoading ? AppGate.splash : AppGate.name;
  }
}

/// Ziel eines Redirects oder `null` (bleiben).
@visibleForTesting
String? gateRedirect(AppGate gate, String location) {
  final target = switch (gate) {
    AppGate.updateRequired => Routes.updateRequired,
    AppGate.splash => Routes.splash,
    AppGate.signedOut => switch (location) {
      Routes.login || Routes.register || Routes.passwordReset => null,
      _ => Routes.login,
    },
    AppGate.registering => Routes.register,
    AppGate.verifyEmail => Routes.verifyEmail,
    AppGate.name => Routes.name,
    AppGate.app => switch (location) {
      Routes.updateRequired ||
      Routes.splash ||
      Routes.login ||
      Routes.register ||
      Routes.passwordReset ||
      Routes.verifyEmail ||
      Routes.name => Routes.today,
      _ => null,
    },
  };
  return target == location ? null : target;
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Brücke Riverpod → go_router: Redirect bei jeder Änderung neu auswerten,
  // ohne den Router neu zu bauen.
  final gate = ValueNotifier(ref.read(appGateProvider));
  ref
    ..listen(appGateProvider, (_, next) => gate.value = next)
    ..onDispose(gate.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: gate,
    redirect: (_, state) => gateRedirect(gate.value, state.matchedLocation),
    routes: appRoutes(),
  );
  ref.onDispose(router.dispose);
  return router;
}

/// Alle Routen; Tests bauen damit einen Router ohne Anmeldung.
List<RouteBase> appRoutes() => [
  _route(Routes.splash, (_) => const SplashScreen()),
  _route(Routes.updateRequired, (_) => const UpdateRequiredScreen()),
  _route(Routes.login, (_) => const LoginScreen()),
  _route(Routes.register, (_) => const RegisterScreen()),
  _route(Routes.passwordReset, (_) => const PasswordResetScreen()),
  _route(Routes.verifyEmail, (_) => const VerifyEmailScreen()),
  _route(Routes.name, (_) => const NameScreen()),
  StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => AppShell(shell: shell),
    branches: [
      for (final (path, screen) in const <(String, Widget)>[
        (Routes.today, TodayScreen()),
        (Routes.recipes, RecipesScreen()),
        (Routes.newRecipe, NewRecipeScreen()),
        (Routes.favorites, FavoritesScreen()),
        (Routes.profile, ProfileScreen()),
      ])
        StatefulShellBranch(routes: [_route(path, (_) => screen)]),
    ],
  ),
  _route(
    Routes.importPhoto,
    (state) => PhotoImportScreen(
      fromGallery: state.uri.queryParameters['source'] == 'gallery',
    ),
  ),
  _route(Routes.importLink, (_) => const LinkImportScreen()),
  _route(
    Routes.createRecipe,
    (state) =>
        RecipeEditorScreen(initialTitle: state.uri.queryParameters['title']),
  ),
  _route(
    Routes.recipePattern,
    (state) => RecipeDetailsScreen(recipeId: state.pathParameters['id']!),
  ),
  _route(
    Routes.editRecipePattern,
    (state) => RecipeEditorScreen(recipeId: state.pathParameters['id']),
  ),
  _route(
    Routes.cookRecipePattern,
    (state) => CookingScreen(
      recipeId: state.pathParameters['id']!,
      servings: int.tryParse(state.uri.queryParameters['servings'] ?? ''),
    ),
  ),
  _route(
    Routes.recipePhotosPattern,
    (state) => RecipePhotosScreen(
      recipeId: state.pathParameters['id']!,
      initialIndex: int.tryParse(state.uri.queryParameters['start'] ?? '') ?? 0,
    ),
  ),
];

GoRoute _route(String path, Widget Function(GoRouterState state) builder) =>
    GoRoute(path: path, builder: (_, state) => builder(state));
