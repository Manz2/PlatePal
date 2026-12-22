// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rezepte mit Herz, neueste zuerst.

@ProviderFor(favoriteRecipes)
final favoriteRecipesProvider = FavoriteRecipesProvider._();

/// Rezepte mit Herz, neueste zuerst.

final class FavoriteRecipesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recipe>>,
          AsyncValue<List<Recipe>>,
          AsyncValue<List<Recipe>>
        >
    with $Provider<AsyncValue<List<Recipe>>> {
  /// Rezepte mit Herz, neueste zuerst.
  FavoriteRecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteRecipesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteRecipesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Recipe>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Recipe>> create(Ref ref) {
    return favoriteRecipes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Recipe>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Recipe>>>(value),
    );
  }
}

String _$favoriteRecipesHash() => r'e1a462d11140f61b51e0c4f2f864a6801e46e345';
