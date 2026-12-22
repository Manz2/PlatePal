// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_photos.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ausgewählte Fotos auf dem Weg zur Seite „Dein Rezept wird abgetippt“.

@ProviderFor(ImportPhotos)
final importPhotosProvider = ImportPhotosProvider._();

/// Ausgewählte Fotos auf dem Weg zur Seite „Dein Rezept wird abgetippt“.
final class ImportPhotosProvider
    extends $NotifierProvider<ImportPhotos, List<String>> {
  /// Ausgewählte Fotos auf dem Weg zur Seite „Dein Rezept wird abgetippt“.
  ImportPhotosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'importPhotosProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$importPhotosHash();

  @$internal
  @override
  ImportPhotos create() => ImportPhotos();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$importPhotosHash() => r'f93a9fc9d6ee15661eeb5a404f2decb34e4f9fe7';

/// Ausgewählte Fotos auf dem Weg zur Seite „Dein Rezept wird abgetippt“.

abstract class _$ImportPhotos extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
