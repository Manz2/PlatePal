// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_list_pending.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rezepte mit Änderungen oder Bildern, die der Server noch nicht hat.

@ProviderFor(pendingRecipes)
final pendingRecipesProvider = PendingRecipesProvider._();

/// Rezepte mit Änderungen oder Bildern, die der Server noch nicht hat.

final class PendingRecipesProvider
    extends
        $FunctionalProvider<
          List<PendingRecipe>,
          List<PendingRecipe>,
          List<PendingRecipe>
        >
    with $Provider<List<PendingRecipe>> {
  /// Rezepte mit Änderungen oder Bildern, die der Server noch nicht hat.
  PendingRecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingRecipesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingRecipesHash();

  @$internal
  @override
  $ProviderElement<List<PendingRecipe>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<PendingRecipe> create(Ref ref) {
    return pendingRecipes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PendingRecipe> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PendingRecipe>>(value),
    );
  }
}

String _$pendingRecipesHash() => r'b9d35e0d49a0104463affc32dfa506d6defd8af3';

/// Ob die Liste Wartendes anzeigt: erst nach [delay], damit der Hinweis mit
/// Netz nicht bei jedem Speichern aufblitzt.

@ProviderFor(PendingNotice)
final pendingNoticeProvider = PendingNoticeProvider._();

/// Ob die Liste Wartendes anzeigt: erst nach [delay], damit der Hinweis mit
/// Netz nicht bei jedem Speichern aufblitzt.
final class PendingNoticeProvider
    extends $NotifierProvider<PendingNotice, bool> {
  /// Ob die Liste Wartendes anzeigt: erst nach [delay], damit der Hinweis mit
  /// Netz nicht bei jedem Speichern aufblitzt.
  PendingNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingNoticeHash();

  @$internal
  @override
  PendingNotice create() => PendingNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$pendingNoticeHash() => r'7a30792ec2b8ae57f2a71e67325bf6cee4f260e7';

/// Ob die Liste Wartendes anzeigt: erst nach [delay], damit der Hinweis mit
/// Netz nicht bei jedem Speichern aufblitzt.

abstract class _$PendingNotice extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
