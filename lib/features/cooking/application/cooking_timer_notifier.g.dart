// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_timer_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Der eine Timer der App; `null`, wenn keiner gestellt ist.
///
/// Er läuft weiter, wenn der Kochmodus zugeht. Maßgeblich ist der
/// Endzeitpunkt: Nach einer Pause im Hintergrund stimmt die Zeit sofort wieder.

@ProviderFor(CookingTimerNotifier)
final cookingTimerProvider = CookingTimerNotifierProvider._();

/// Der eine Timer der App; `null`, wenn keiner gestellt ist.
///
/// Er läuft weiter, wenn der Kochmodus zugeht. Maßgeblich ist der
/// Endzeitpunkt: Nach einer Pause im Hintergrund stimmt die Zeit sofort wieder.
final class CookingTimerNotifierProvider
    extends $NotifierProvider<CookingTimerNotifier, CookingTimer?> {
  /// Der eine Timer der App; `null`, wenn keiner gestellt ist.
  ///
  /// Er läuft weiter, wenn der Kochmodus zugeht. Maßgeblich ist der
  /// Endzeitpunkt: Nach einer Pause im Hintergrund stimmt die Zeit sofort wieder.
  CookingTimerNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookingTimerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookingTimerNotifierHash();

  @$internal
  @override
  CookingTimerNotifier create() => CookingTimerNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CookingTimer? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CookingTimer?>(value),
    );
  }
}

String _$cookingTimerNotifierHash() =>
    r'dfa39724a1bcd9e6451857ed07e1b332e8c5331a';

/// Der eine Timer der App; `null`, wenn keiner gestellt ist.
///
/// Er läuft weiter, wenn der Kochmodus zugeht. Maßgeblich ist der
/// Endzeitpunkt: Nach einer Pause im Hintergrund stimmt die Zeit sofort wieder.

abstract class _$CookingTimerNotifier extends $Notifier<CookingTimer?> {
  CookingTimer? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CookingTimer?, CookingTimer?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CookingTimer?, CookingTimer?>,
              CookingTimer?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
