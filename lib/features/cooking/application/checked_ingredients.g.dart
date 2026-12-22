// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checked_ingredients.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Alle Haken dieser Sitzung. Hört nicht auf die Rezepte, sonst hielte es deren
/// Stream über einen Kontowechsel hinweg fest.

@ProviderFor(_SessionChecks)
final _sessionChecksProvider = _SessionChecksProvider._();

/// Alle Haken dieser Sitzung. Hört nicht auf die Rezepte, sonst hielte es deren
/// Stream über einen Kontowechsel hinweg fest.
final class _SessionChecksProvider
    extends $NotifierProvider<_SessionChecks, Map<String, _Checks>> {
  /// Alle Haken dieser Sitzung. Hört nicht auf die Rezepte, sonst hielte es deren
  /// Stream über einen Kontowechsel hinweg fest.
  _SessionChecksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_sessionChecksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_sessionChecksHash();

  @$internal
  @override
  _SessionChecks create() => _SessionChecks();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, _Checks> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, _Checks>>(value),
    );
  }
}

String _$_sessionChecksHash() => r'08d05b715b896e0b87c9ae0c94e64acfaaa4d19c';

/// Alle Haken dieser Sitzung. Hört nicht auf die Rezepte, sonst hielte es deren
/// Stream über einen Kontowechsel hinweg fest.

abstract class _$SessionChecks extends $Notifier<Map<String, _Checks>> {
  Map<String, _Checks> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, _Checks>, Map<String, _Checks>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, _Checks>, Map<String, _Checks>>,
              Map<String, _Checks>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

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
         isAutoDispose: true,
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
    r'1d86411c423a2a027d2fc20a848ca5996d8eec7c';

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
        isAutoDispose: true,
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
