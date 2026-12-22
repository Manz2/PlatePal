// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_images.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(remoteImages)
final remoteImagesProvider = RemoteImagesProvider._();

final class RemoteImagesProvider
    extends $FunctionalProvider<RemoteImages, RemoteImages, RemoteImages>
    with $Provider<RemoteImages> {
  RemoteImagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteImagesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteImagesHash();

  @$internal
  @override
  $ProviderElement<RemoteImages> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RemoteImages create(Ref ref) {
    return remoteImages(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteImages value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteImages>(value),
    );
  }
}

String _$remoteImagesHash() => r'01124a7fdaea956fc0a2f4513458e20e83664de1';
