// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_import.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
/// spätes Ergebnis verworfen.

@ProviderFor(RecipeImport)
final recipeImportProvider = RecipeImportFamily._();

/// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
/// spätes Ergebnis verworfen.
final class RecipeImportProvider
    extends $NotifierProvider<RecipeImport, RecipeImportState> {
  /// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
  /// spätes Ergebnis verworfen.
  RecipeImportProvider._({
    required RecipeImportFamily super.from,
    required ImportKind super.argument,
  }) : super(
         retry: null,
         name: r'recipeImportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeImportHash();

  @override
  String toString() {
    return r'recipeImportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipeImport create() => RecipeImport();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeImportState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeImportState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeImportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeImportHash() => r'c65952cde26b769ed2f412fa54b91a33132d97f7';

/// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
/// spätes Ergebnis verworfen.

final class RecipeImportFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeImport,
          RecipeImportState,
          RecipeImportState,
          RecipeImportState,
          ImportKind
        > {
  RecipeImportFamily._()
    : super(
        retry: null,
        name: r'recipeImportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
  /// spätes Ergebnis verworfen.

  RecipeImportProvider call(ImportKind kind) =>
      RecipeImportProvider._(argument: kind, from: this);

  @override
  String toString() => r'recipeImportProvider';
}

/// Ein KI-Import. Verlässt der Nutzer die Seite oder bricht ab, wird ein
/// spätes Ergebnis verworfen.

abstract class _$RecipeImport extends $Notifier<RecipeImportState> {
  late final _$args = ref.$arg as ImportKind;
  ImportKind get kind => _$args;

  RecipeImportState build(ImportKind kind);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeImportState, RecipeImportState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeImportState, RecipeImportState>,
              RecipeImportState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
