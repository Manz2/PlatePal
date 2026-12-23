// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_list_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Suche und Filter der Liste. Ein anderes Konto erbt beides nicht.

@ProviderFor(RecipeListFilter)
final recipeListFilterProvider = RecipeListFilterProvider._();

/// Suche und Filter der Liste. Ein anderes Konto erbt beides nicht.
final class RecipeListFilterProvider
    extends $NotifierProvider<RecipeListFilter, RecipeFilter> {
  /// Suche und Filter der Liste. Ein anderes Konto erbt beides nicht.
  RecipeListFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeListFilterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeListFilterHash();

  @$internal
  @override
  RecipeListFilter create() => RecipeListFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeFilter>(value),
    );
  }
}

String _$recipeListFilterHash() => r'37d5b299aa53f9704bf3825b605301e48c82b0cd';

/// Suche und Filter der Liste. Ein anderes Konto erbt beides nicht.

abstract class _$RecipeListFilter extends $Notifier<RecipeFilter> {
  RecipeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeFilter, RecipeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeFilter, RecipeFilter>,
              RecipeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Alle Rezepte sortiert und mit Suchtext. Ein gerade gelöschtes steht noch an
/// seiner alten Stelle, solange „Rückgängig“ gilt.

@ProviderFor(recipeSearchIndex)
final recipeSearchIndexProvider = RecipeSearchIndexProvider._();

/// Alle Rezepte sortiert und mit Suchtext. Ein gerade gelöschtes steht noch an
/// seiner alten Stelle, solange „Rückgängig“ gilt.

final class RecipeSearchIndexProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchableRecipe>>,
          AsyncValue<List<SearchableRecipe>>,
          AsyncValue<List<SearchableRecipe>>
        >
    with $Provider<AsyncValue<List<SearchableRecipe>>> {
  /// Alle Rezepte sortiert und mit Suchtext. Ein gerade gelöschtes steht noch an
  /// seiner alten Stelle, solange „Rückgängig“ gilt.
  RecipeSearchIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeSearchIndexProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeSearchIndexHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<SearchableRecipe>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<SearchableRecipe>> create(Ref ref) {
    return recipeSearchIndex(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<SearchableRecipe>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<SearchableRecipe>>>(
        value,
      ),
    );
  }
}

String _$recipeSearchIndexHash() => r'55c2d16254e0efb0120539897194db5db61b08aa';

/// Was die Liste gerade zeigt.

@ProviderFor(recipeList)
final recipeListProvider = RecipeListProvider._();

/// Was die Liste gerade zeigt.

final class RecipeListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchableRecipe>>,
          AsyncValue<List<SearchableRecipe>>,
          AsyncValue<List<SearchableRecipe>>
        >
    with $Provider<AsyncValue<List<SearchableRecipe>>> {
  /// Was die Liste gerade zeigt.
  RecipeListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeListHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<SearchableRecipe>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<SearchableRecipe>> create(Ref ref) {
    return recipeList(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<SearchableRecipe>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<SearchableRecipe>>>(
        value,
      ),
    );
  }
}

String _$recipeListHash() => r'da1a9046f1fc07eb9afa75ef4de360fca371cbaf';

/// Ob die Suche ohne den Filter nach Ernährung etwas fände.

@ProviderFor(recipeListHiddenByFilter)
final recipeListHiddenByFilterProvider = RecipeListHiddenByFilterProvider._();

/// Ob die Suche ohne den Filter nach Ernährung etwas fände.

final class RecipeListHiddenByFilterProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Ob die Suche ohne den Filter nach Ernährung etwas fände.
  RecipeListHiddenByFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeListHiddenByFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeListHiddenByFilterHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return recipeListHiddenByFilter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$recipeListHiddenByFilterHash() =>
    r'2145c2b71ad0eb1e5b3693480f1a853633bc983d';

/// Farbplatz jedes Rezepts in der ungefilterten Liste, für Screens außerhalb
/// der Liste.

@ProviderFor(recipeColorSlots)
final recipeColorSlotsProvider = RecipeColorSlotsProvider._();

/// Farbplatz jedes Rezepts in der ungefilterten Liste, für Screens außerhalb
/// der Liste.

final class RecipeColorSlotsProvider
    extends
        $FunctionalProvider<
          Map<String, int>,
          Map<String, int>,
          Map<String, int>
        >
    with $Provider<Map<String, int>> {
  /// Farbplatz jedes Rezepts in der ungefilterten Liste, für Screens außerhalb
  /// der Liste.
  RecipeColorSlotsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeColorSlotsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeColorSlotsHash();

  @$internal
  @override
  $ProviderElement<Map<String, int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Map<String, int> create(Ref ref) {
    return recipeColorSlots(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, int>>(value),
    );
  }
}

String _$recipeColorSlotsHash() => r'664b629aca235b82bd4183b51b9cc90c960f9bb9';
