// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_signal.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(alarmSignal)
final alarmSignalProvider = AlarmSignalProvider._();

final class AlarmSignalProvider
    extends $FunctionalProvider<AlarmSignal, AlarmSignal, AlarmSignal>
    with $Provider<AlarmSignal> {
  AlarmSignalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alarmSignalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alarmSignalHash();

  @$internal
  @override
  $ProviderElement<AlarmSignal> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlarmSignal create(Ref ref) {
    return alarmSignal(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlarmSignal value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlarmSignal>(value),
    );
  }
}

String _$alarmSignalHash() => r'312f1231253017ba56d975b688eb869c3075fd20';
