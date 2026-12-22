// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(openLink)
final openLinkProvider = OpenLinkProvider._();

final class OpenLinkProvider
    extends $FunctionalProvider<OpenLink, OpenLink, OpenLink>
    with $Provider<OpenLink> {
  OpenLinkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openLinkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openLinkHash();

  @$internal
  @override
  $ProviderElement<OpenLink> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OpenLink create(Ref ref) {
    return openLink(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenLink value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenLink>(value),
    );
  }
}

String _$openLinkHash() => r'453acee49c27679011ad05c8e468f7943b3a0feb';
