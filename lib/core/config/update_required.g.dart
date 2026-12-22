// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_required.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Version dieser Installation; `null`, wenn sie sich nicht lesen lässt.

@ProviderFor(installedVersion)
final installedVersionProvider = InstalledVersionProvider._();

/// Version dieser Installation; `null`, wenn sie sich nicht lesen lässt.

final class InstalledVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppVersion?>,
          AppVersion?,
          FutureOr<AppVersion?>
        >
    with $FutureModifier<AppVersion?>, $FutureProvider<AppVersion?> {
  /// Version dieser Installation; `null`, wenn sie sich nicht lesen lässt.
  InstalledVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedVersionHash();

  @$internal
  @override
  $FutureProviderElement<AppVersion?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AppVersion?> create(Ref ref) {
    return installedVersion(ref);
  }
}

String _$installedVersionHash() => r'd001e0672e23205ce5d5c84522d0ef00635c5520';

/// `true`, wenn `config/app` eine neuere Version verlangt. Einmal je Start und
/// nur mit Antwort vom Server: Ohne Netz oder bei Fehlern bleibt es bei
/// `false`, die App sperrt sich nie auf Verdacht.

@ProviderFor(updateRequired)
final updateRequiredProvider = UpdateRequiredProvider._();

/// `true`, wenn `config/app` eine neuere Version verlangt. Einmal je Start und
/// nur mit Antwort vom Server: Ohne Netz oder bei Fehlern bleibt es bei
/// `false`, die App sperrt sich nie auf Verdacht.

final class UpdateRequiredProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// `true`, wenn `config/app` eine neuere Version verlangt. Einmal je Start und
  /// nur mit Antwort vom Server: Ohne Netz oder bei Fehlern bleibt es bei
  /// `false`, die App sperrt sich nie auf Verdacht.
  UpdateRequiredProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateRequiredProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateRequiredHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return updateRequired(ref);
  }
}

String _$updateRequiredHash() => r'1dbb3c8cd9d56b66af26498ff1aca31eff3b96d9';
