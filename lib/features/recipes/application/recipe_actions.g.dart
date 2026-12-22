// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Alle schreibenden Aktionen an Rezepten.
///
/// Sie wirken sofort auf `recipesProvider`, auch ohne Netz. Lehnt der Server
/// später ab, nimmt Firestore die Änderung zurück und [RecipeActionsState]
/// trägt den Fehler.

@ProviderFor(RecipeActions)
final recipeActionsProvider = RecipeActionsProvider._();

/// Alle schreibenden Aktionen an Rezepten.
///
/// Sie wirken sofort auf `recipesProvider`, auch ohne Netz. Lehnt der Server
/// später ab, nimmt Firestore die Änderung zurück und [RecipeActionsState]
/// trägt den Fehler.
final class RecipeActionsProvider
    extends $NotifierProvider<RecipeActions, RecipeActionsState> {
  /// Alle schreibenden Aktionen an Rezepten.
  ///
  /// Sie wirken sofort auf `recipesProvider`, auch ohne Netz. Lehnt der Server
  /// später ab, nimmt Firestore die Änderung zurück und [RecipeActionsState]
  /// trägt den Fehler.
  RecipeActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeActionsHash();

  @$internal
  @override
  RecipeActions create() => RecipeActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeActionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeActionsState>(value),
    );
  }
}

String _$recipeActionsHash() => r'0fd10e6f4f013fb68356f9a465be192dc3f00b37';

/// Alle schreibenden Aktionen an Rezepten.
///
/// Sie wirken sofort auf `recipesProvider`, auch ohne Netz. Lehnt der Server
/// später ab, nimmt Firestore die Änderung zurück und [RecipeActionsState]
/// trägt den Fehler.

abstract class _$RecipeActions extends $Notifier<RecipeActionsState> {
  RecipeActionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeActionsState, RecipeActionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeActionsState, RecipeActionsState>,
              RecipeActionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
