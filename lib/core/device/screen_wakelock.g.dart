// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_wakelock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setScreenWakelock)
final setScreenWakelockProvider = SetScreenWakelockProvider._();

final class SetScreenWakelockProvider
    extends
        $FunctionalProvider<
          SetScreenWakelock,
          SetScreenWakelock,
          SetScreenWakelock
        >
    with $Provider<SetScreenWakelock> {
  SetScreenWakelockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setScreenWakelockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setScreenWakelockHash();

  @$internal
  @override
  $ProviderElement<SetScreenWakelock> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetScreenWakelock create(Ref ref) {
    return setScreenWakelock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetScreenWakelock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetScreenWakelock>(value),
    );
  }
}

String _$setScreenWakelockHash() => r'9a6517e1edb6bd9fa49c8a81aa761495b82fbc26';

/// Hält den Bildschirm an, solange jemand zuhört.

@ProviderFor(keepScreenOn)
final keepScreenOnProvider = KeepScreenOnProvider._();

/// Hält den Bildschirm an, solange jemand zuhört.

final class KeepScreenOnProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Hält den Bildschirm an, solange jemand zuhört.
  KeepScreenOnProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keepScreenOnProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keepScreenOnHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return keepScreenOn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$keepScreenOnHash() => r'34e4b5082a022af1ef6c8d4082822caf7f30dc39';
