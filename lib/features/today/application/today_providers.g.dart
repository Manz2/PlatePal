// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Zufall für den Vorschlag; in Tests mit festem Startwert.

@ProviderFor(todayRandom)
final todayRandomProvider = TodayRandomProvider._();

/// Zufall für den Vorschlag; in Tests mit festem Startwert.

final class TodayRandomProvider
    extends $FunctionalProvider<Random, Random, Random>
    with $Provider<Random> {
  /// Zufall für den Vorschlag; in Tests mit festem Startwert.
  TodayRandomProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayRandomProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayRandomHash();

  @$internal
  @override
  $ProviderElement<Random> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Random create(Ref ref) {
    return todayRandom(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Random value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Random>(value),
    );
  }
}

String _$todayRandomHash() => r'55c2aed5f2b8cccbaebf843105b942488a3ece2d';

/// Das vorgeschlagene Rezept; `null` ohne Rezepte.
///
/// Der Stand liegt auf dem Gerät, damit der Vorschlag auch nach einem Neustart
/// der App den Tag über bleibt.

@ProviderFor(TodayRecipe)
final todayRecipeProvider = TodayRecipeProvider._();

/// Das vorgeschlagene Rezept; `null` ohne Rezepte.
///
/// Der Stand liegt auf dem Gerät, damit der Vorschlag auch nach einem Neustart
/// der App den Tag über bleibt.
final class TodayRecipeProvider
    extends $NotifierProvider<TodayRecipe, AsyncValue<Recipe?>> {
  /// Das vorgeschlagene Rezept; `null` ohne Rezepte.
  ///
  /// Der Stand liegt auf dem Gerät, damit der Vorschlag auch nach einem Neustart
  /// der App den Tag über bleibt.
  TodayRecipeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayRecipeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayRecipeHash();

  @$internal
  @override
  TodayRecipe create() => TodayRecipe();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Recipe?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Recipe?>>(value),
    );
  }
}

String _$todayRecipeHash() => r'b98d8c17d44456e4304d99eec139af5aebf2dc84';

/// Das vorgeschlagene Rezept; `null` ohne Rezepte.
///
/// Der Stand liegt auf dem Gerät, damit der Vorschlag auch nach einem Neustart
/// der App den Tag über bleibt.

abstract class _$TodayRecipe extends $Notifier<AsyncValue<Recipe?>> {
  AsyncValue<Recipe?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Recipe?>, AsyncValue<Recipe?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Recipe?>, AsyncValue<Recipe?>>,
              AsyncValue<Recipe?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
