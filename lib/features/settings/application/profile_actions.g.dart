// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Name und Bild ändern. Wie bei den Rezepten wartet die UI nicht auf den
/// Server; lehnt er später ab, trägt der Zustand den Fehler.

@ProviderFor(ProfileActions)
final profileActionsProvider = ProfileActionsProvider._();

/// Name und Bild ändern. Wie bei den Rezepten wartet die UI nicht auf den
/// Server; lehnt er später ab, trägt der Zustand den Fehler.
final class ProfileActionsProvider
    extends $NotifierProvider<ProfileActions, ProfileActionsState> {
  /// Name und Bild ändern. Wie bei den Rezepten wartet die UI nicht auf den
  /// Server; lehnt er später ab, trägt der Zustand den Fehler.
  ProfileActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileActionsHash();

  @$internal
  @override
  ProfileActions create() => ProfileActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileActionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileActionsState>(value),
    );
  }
}

String _$profileActionsHash() => r'a9ba3c27e9c89288769d78d4841bd1b0c15ab9e3';

/// Name und Bild ändern. Wie bei den Rezepten wartet die UI nicht auf den
/// Server; lehnt er später ab, trägt der Zustand den Fehler.

abstract class _$ProfileActions extends $Notifier<ProfileActionsState> {
  ProfileActionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProfileActionsState, ProfileActionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProfileActionsState, ProfileActionsState>,
              ProfileActionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
