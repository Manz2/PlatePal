// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bilder des angemeldeten Kontos. `core` kennt die Anmeldung nicht, deshalb
/// setzt `bootstrap.dart` die Umsetzung aus `app/image_sync.dart` ein.

@ProviderFor(imageStore)
final imageStoreProvider = ImageStoreProvider._();

/// Bilder des angemeldeten Kontos. `core` kennt die Anmeldung nicht, deshalb
/// setzt `bootstrap.dart` die Umsetzung aus `app/image_sync.dart` ein.

final class ImageStoreProvider
    extends $FunctionalProvider<ImageStore, ImageStore, ImageStore>
    with $Provider<ImageStore> {
  /// Bilder des angemeldeten Kontos. `core` kennt die Anmeldung nicht, deshalb
  /// setzt `bootstrap.dart` die Umsetzung aus `app/image_sync.dart` ein.
  ImageStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageStoreHash();

  @$internal
  @override
  $ProviderElement<ImageStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageStore create(Ref ref) {
    return imageStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageStore>(value),
    );
  }
}

String _$imageStoreHash() => r'c80f8365047172cdecffae68d97b4ea3d898b9d9';

/// Datei zu einem Storage-Pfad.

@ProviderFor(imageFile)
final imageFileProvider = ImageFileFamily._();

/// Datei zu einem Storage-Pfad.

final class ImageFileProvider
    extends $FunctionalProvider<AsyncValue<File>, File, FutureOr<File>>
    with $FutureModifier<File>, $FutureProvider<File> {
  /// Datei zu einem Storage-Pfad.
  ImageFileProvider._({
    required ImageFileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'imageFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$imageFileHash();

  @override
  String toString() {
    return r'imageFileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<File> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File> create(Ref ref) {
    final argument = this.argument as String;
    return imageFile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ImageFileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$imageFileHash() => r'0913a04a5bda3e667bd349fa6ecad8648f25967d';

/// Datei zu einem Storage-Pfad.

final class ImageFileFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<File>, String> {
  ImageFileFamily._()
    : super(
        retry: null,
        name: r'imageFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Datei zu einem Storage-Pfad.

  ImageFileProvider call(String path) =>
      ImageFileProvider._(argument: path, from: this);

  @override
  String toString() => r'imageFileProvider';
}

/// Storage-Pfade, die noch auf den Upload warten.

@ProviderFor(pendingImages)
final pendingImagesProvider = PendingImagesProvider._();

/// Storage-Pfade, die noch auf den Upload warten.

final class PendingImagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// Storage-Pfade, die noch auf den Upload warten.
  PendingImagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingImagesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingImagesHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return pendingImages(ref);
  }
}

String _$pendingImagesHash() => r'039900c094d6b44945f6e5f6217251a01254a804';
