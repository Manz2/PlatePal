// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'name_submission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Speichert den Namen beim ersten Login, ohne auf den Server zu warten.
/// Bleibt bestehen, weil die Seite schon mit dem lokalen Stand weitergeht:
/// Lehnt der Server ab, stehen Eingabe und Fehler wieder da.

@ProviderFor(NameSubmission)
final nameSubmissionProvider = NameSubmissionProvider._();

/// Speichert den Namen beim ersten Login, ohne auf den Server zu warten.
/// Bleibt bestehen, weil die Seite schon mit dem lokalen Stand weitergeht:
/// Lehnt der Server ab, stehen Eingabe und Fehler wieder da.
final class NameSubmissionProvider
    extends $NotifierProvider<NameSubmission, NameSubmissionState?> {
  /// Speichert den Namen beim ersten Login, ohne auf den Server zu warten.
  /// Bleibt bestehen, weil die Seite schon mit dem lokalen Stand weitergeht:
  /// Lehnt der Server ab, stehen Eingabe und Fehler wieder da.
  NameSubmissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nameSubmissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nameSubmissionHash();

  @$internal
  @override
  NameSubmission create() => NameSubmission();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NameSubmissionState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NameSubmissionState?>(value),
    );
  }
}

String _$nameSubmissionHash() => r'0a093ab56d468d82993323fde4db8320a5f501e6';

/// Speichert den Namen beim ersten Login, ohne auf den Server zu warten.
/// Bleibt bestehen, weil die Seite schon mit dem lokalen Stand weitergeht:
/// Lehnt der Server ab, stehen Eingabe und Fehler wieder da.

abstract class _$NameSubmission extends $Notifier<NameSubmissionState?> {
  NameSubmissionState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NameSubmissionState?, NameSubmissionState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NameSubmissionState?, NameSubmissionState?>,
              NameSubmissionState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
