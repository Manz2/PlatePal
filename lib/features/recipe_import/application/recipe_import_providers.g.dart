// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_import_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `null` ohne angemeldetes Konto.

@ProviderFor(recipeImportRepository)
final recipeImportRepositoryProvider = RecipeImportRepositoryProvider._();

/// `null` ohne angemeldetes Konto.

final class RecipeImportRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeImportRepository?,
          RecipeImportRepository?,
          RecipeImportRepository?
        >
    with $Provider<RecipeImportRepository?> {
  /// `null` ohne angemeldetes Konto.
  RecipeImportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeImportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeImportRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeImportRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeImportRepository? create(Ref ref) {
    return recipeImportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeImportRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeImportRepository?>(value),
    );
  }
}

String _$recipeImportRepositoryHash() =>
    r'78e0a5c377588e467a63209c98bf313632d24168';

/// Ergebnis des letzten Imports, das der Editor übernimmt.

@ProviderFor(ImportResult)
final importResultProvider = ImportResultProvider._();

/// Ergebnis des letzten Imports, das der Editor übernimmt.
final class ImportResultProvider
    extends $NotifierProvider<ImportResult, ImportedRecipe?> {
  /// Ergebnis des letzten Imports, das der Editor übernimmt.
  ImportResultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'importResultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$importResultHash();

  @$internal
  @override
  ImportResult create() => ImportResult();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImportedRecipe? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImportedRecipe?>(value),
    );
  }
}

String _$importResultHash() => r'904296df7d60a32e64c491940b51f1c3ea886281';

/// Ergebnis des letzten Imports, das der Editor übernimmt.

abstract class _$ImportResult extends $Notifier<ImportedRecipe?> {
  ImportedRecipe? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ImportedRecipe?, ImportedRecipe?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImportedRecipe?, ImportedRecipe?>,
              ImportedRecipe?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
