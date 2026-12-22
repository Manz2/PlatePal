// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
///
/// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
/// währenddessen, bleibt er stehen.

@ProviderFor(RecipeEditor)
final recipeEditorProvider = RecipeEditorFamily._();

/// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
///
/// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
/// währenddessen, bleibt er stehen.
final class RecipeEditorProvider
    extends $AsyncNotifierProvider<RecipeEditor, RecipeEditorState?> {
  /// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
  ///
  /// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
  /// währenddessen, bleibt er stehen.
  RecipeEditorProvider._({
    required RecipeEditorFamily super.from,
    required ({String? recipeId, String? initialTitle}) super.argument,
  }) : super(
         retry: null,
         name: r'recipeEditorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeEditorHash();

  @override
  String toString() {
    return r'recipeEditorProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RecipeEditor create() => RecipeEditor();

  @override
  bool operator ==(Object other) {
    return other is RecipeEditorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeEditorHash() => r'f35daef4a338e6a36c01cd09041b80a11408e2b6';

/// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
///
/// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
/// währenddessen, bleibt er stehen.

final class RecipeEditorFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeEditor,
          AsyncValue<RecipeEditorState?>,
          RecipeEditorState?,
          FutureOr<RecipeEditorState?>,
          ({String? recipeId, String? initialTitle})
        > {
  RecipeEditorFamily._()
    : super(
        retry: null,
        name: r'recipeEditorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
  ///
  /// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
  /// währenddessen, bleibt er stehen.

  RecipeEditorProvider call({String? recipeId, String? initialTitle}) =>
      RecipeEditorProvider._(
        argument: (recipeId: recipeId, initialTitle: initialTitle),
        from: this,
      );

  @override
  String toString() => r'recipeEditorProvider';
}

/// Entwurf im Editor. `null`, wenn es das Rezept nicht (mehr) gibt.
///
/// Der Entwurf entsteht einmal beim Öffnen. Ändert ein anderes Gerät das Rezept
/// währenddessen, bleibt er stehen.

abstract class _$RecipeEditor extends $AsyncNotifier<RecipeEditorState?> {
  late final _$args = ref.$arg as ({String? recipeId, String? initialTitle});
  String? get recipeId => _$args.recipeId;
  String? get initialTitle => _$args.initialTitle;

  FutureOr<RecipeEditorState?> build({String? recipeId, String? initialTitle});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<RecipeEditorState?>, RecipeEditorState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<RecipeEditorState?>, RecipeEditorState?>,
              AsyncValue<RecipeEditorState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(recipeId: _$args.recipeId, initialTitle: _$args.initialTitle),
    );
  }
}
