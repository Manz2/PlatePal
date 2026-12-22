import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/images/image_store.dart';
import '../domain/recipe.dart';
import 'recipe_providers.dart';

part 'recipe_list_pending.g.dart';

/// Ein Rezept, von dem noch etwas auf diesem Gerät wartet.
typedef PendingRecipe = ({Recipe recipe, bool changed, bool images});

/// Rezepte mit Änderungen oder Bildern, die der Server noch nicht hat.
@riverpod
List<PendingRecipe> pendingRecipes(Ref ref) {
  final paths = ref.watch(pendingImagesProvider).value ?? const {};
  return [
    for (final recipe in ref.watch(recipesProvider).value ?? const <Recipe>[])
      if ((
            recipe: recipe,
            changed: recipe.hasPendingWrites,
            images: [?recipe.cover, ...recipe.attachments].any(
              (image) =>
                  paths.contains(image.path) || paths.contains(image.thumbPath),
            ),
          )
          case final pending when pending.changed || pending.images)
        pending,
  ];
}

/// Ob die Liste Wartendes anzeigt: erst nach [delay], damit der Hinweis mit
/// Netz nicht bei jedem Speichern aufblitzt.
@riverpod
class PendingNotice extends _$PendingNotice {
  static const delay = Duration(seconds: 2);

  @override
  bool build() {
    final waiting = ref.watch(
      pendingRecipesProvider.select((pending) => pending.isNotEmpty),
    );
    if (waiting) {
      final timer = Timer(delay, () => state = true);
      ref.onDispose(timer.cancel);
    }
    return false;
  }
}
