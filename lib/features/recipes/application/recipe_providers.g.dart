// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `null` ohne angemeldetes Konto.

@ProviderFor(recipesRepository)
final recipesRepositoryProvider = RecipesRepositoryProvider._();

/// `null` ohne angemeldetes Konto.

final class RecipesRepositoryProvider
    extends
        $FunctionalProvider<
          RecipesRepository?,
          RecipesRepository?,
          RecipesRepository?
        >
    with $Provider<RecipesRepository?> {
  /// `null` ohne angemeldetes Konto.
  RecipesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipesRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipesRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipesRepository? create(Ref ref) {
    return recipesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipesRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipesRepository?>(value),
    );
  }
}

String _$recipesRepositoryHash() => r'04979cccf072d6d7546f1d08a7acc26005f356cd';

/// Alle Rezepte des Kontos, neueste zuerst.
///
/// Nicht `keepAlive`: Beim Neuladen behält Riverpod den letzten Stand, und ein
/// anderes Konto sähe kurz fremde Rezepte. Die Tabs halten den Stream am Leben,
/// bis die Sitzung endet.

@ProviderFor(recipes)
final recipesProvider = RecipesProvider._();

/// Alle Rezepte des Kontos, neueste zuerst.
///
/// Nicht `keepAlive`: Beim Neuladen behält Riverpod den letzten Stand, und ein
/// anderes Konto sähe kurz fremde Rezepte. Die Tabs halten den Stream am Leben,
/// bis die Sitzung endet.

final class RecipesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recipe>>,
          List<Recipe>,
          Stream<List<Recipe>>
        >
    with $FutureModifier<List<Recipe>>, $StreamProvider<List<Recipe>> {
  /// Alle Rezepte des Kontos, neueste zuerst.
  ///
  /// Nicht `keepAlive`: Beim Neuladen behält Riverpod den letzten Stand, und ein
  /// anderes Konto sähe kurz fremde Rezepte. Die Tabs halten den Stream am Leben,
  /// bis die Sitzung endet.
  RecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipesHash();

  @$internal
  @override
  $StreamProviderElement<List<Recipe>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Recipe>> create(Ref ref) {
    return recipes(ref);
  }
}

String _$recipesHash() => r'dec89ec854a6f6f1ab47a52a087211e970d16e50';

/// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.

@ProviderFor(recipe)
final recipeProvider = RecipeFamily._();

/// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.

final class RecipeProvider
    extends
        $FunctionalProvider<
          AsyncValue<Recipe?>,
          AsyncValue<Recipe?>,
          AsyncValue<Recipe?>
        >
    with $Provider<AsyncValue<Recipe?>> {
  /// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.
  RecipeProvider._({
    required RecipeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeHash();

  @override
  String toString() {
    return r'recipeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Recipe?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Recipe?> create(Ref ref) {
    final argument = this.argument as String;
    return recipe(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Recipe?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Recipe?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeHash() => r'e83935fc1ec021869514623f4da760457eec170f';

/// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.

final class RecipeFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Recipe?>, String> {
  RecipeFamily._()
    : super(
        retry: null,
        name: r'recipeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Ein Rezept aus dem gemeinsamen Stream; `null`, wenn es nicht (mehr) existiert.

  RecipeProvider call(String id) => RecipeProvider._(argument: id, from: this);

  @override
  String toString() => r'recipeProvider';
}

/// Farbplatz jedes Rezepts. Ältere Rezepte behalten ihren Platz, wenn neue
/// dazukommen, und Nachbarn in der Liste haben verschiedene Farben.

@ProviderFor(recipeColorSlots)
final recipeColorSlotsProvider = RecipeColorSlotsProvider._();

/// Farbplatz jedes Rezepts. Ältere Rezepte behalten ihren Platz, wenn neue
/// dazukommen, und Nachbarn in der Liste haben verschiedene Farben.

final class RecipeColorSlotsProvider
    extends
        $FunctionalProvider<
          Map<String, int>,
          Map<String, int>,
          Map<String, int>
        >
    with $Provider<Map<String, int>> {
  /// Farbplatz jedes Rezepts. Ältere Rezepte behalten ihren Platz, wenn neue
  /// dazukommen, und Nachbarn in der Liste haben verschiedene Farben.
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

String _$recipeColorSlotsHash() => r'65541148eea8222122e60658722e5b33bc0cc297';
