// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checked_ingredients.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.

@ProviderFor(CheckedIngredients)
final checkedIngredientsProvider = CheckedIngredientsFamily._();

/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.
final class CheckedIngredientsProvider
    extends $NotifierProvider<CheckedIngredients, Set<int>> {
  /// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
  /// gemeinsam für Detailseite und Kochmodus.
  CheckedIngredientsProvider._({
    required CheckedIngredientsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'checkedIngredientsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkedIngredientsHash();

  @override
  String toString() {
    return r'checkedIngredientsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CheckedIngredients create() => CheckedIngredients();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckedIngredientsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkedIngredientsHash() =>
    r'8d20d889dd9bcbf86e267dca122f04c099665c6d';

/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.

final class CheckedIngredientsFamily extends $Family
    with
        $ClassFamilyOverride<
          CheckedIngredients,
          Set<int>,
          Set<int>,
          Set<int>,
          String
        > {
  CheckedIngredientsFamily._()
    : super(
        retry: null,
        name: r'checkedIngredientsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
  /// gemeinsam für Detailseite und Kochmodus.

  CheckedIngredientsProvider call(String recipeId) =>
      CheckedIngredientsProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'checkedIngredientsProvider';
}

/// Stellen der abgehakten Zutaten eines Rezepts, für diese Sitzung und
/// gemeinsam für Detailseite und Kochmodus.

abstract class _$CheckedIngredients extends $Notifier<Set<int>> {
  late final _$args = ref.$arg as String;
  String get recipeId => _$args;

  Set<int> build(String recipeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
