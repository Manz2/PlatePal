// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Setzt offene Uploads beim Start, beim Kontowechsel und bei der Rückkehr in
/// den Vordergrund fort. Wird von der App einmal beobachtet.

@ProviderFor(imageUploads)
final imageUploadsProvider = ImageUploadsProvider._();

/// Setzt offene Uploads beim Start, beim Kontowechsel und bei der Rückkehr in
/// den Vordergrund fort. Wird von der App einmal beobachtet.

final class ImageUploadsProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Setzt offene Uploads beim Start, beim Kontowechsel und bei der Rückkehr in
  /// den Vordergrund fort. Wird von der App einmal beobachtet.
  ImageUploadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageUploadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageUploadsHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return imageUploads(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$imageUploadsHash() => r'e456f076e03ff8c3729922fd496cee9d8614d6a4';
