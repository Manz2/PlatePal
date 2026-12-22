import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/async_page.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../application/recipe_actions.dart';
import '../application/recipe_providers.dart';
import '../domain/recipe.dart';
import 'delete_recipe_sheet.dart';
import 'details/recipe_content.dart';
import 'details/recipe_header.dart';
import 'details/recipe_menu.dart';

/// Ein Rezept ansehen, umrechnen, abhaken und von hier aus kochen.
class RecipeDetailsScreen extends ConsumerStatefulWidget {
  const RecipeDetailsScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends ConsumerState<RecipeDetailsScreen> {
  /// Gerade hier gelöscht: bleibt stehen, bis die Seite weg ist.
  Recipe? _deleted;

  void _back() => context.canPop() ? context.pop() : context.go(Routes.recipes);

  Future<void> _openMenu(Recipe recipe) async {
    final action = await showRecipeMenu(context, recipe.title);
    if (!mounted) return;
    switch (action) {
      case RecipeMenuAction.edit:
        unawaited(context.push(Routes.editRecipe(recipe.id)));
      case RecipeMenuAction.delete:
        final confirmed = await showDeleteRecipeSheet(
          context,
          title: recipe.title,
        );
        if (confirmed && mounted) _delete(recipe);
      case null:
    }
  }

  void _delete(Recipe opened) {
    // Stand von jetzt, damit „Rückgängig“ nichts Altes zurückholt.
    final recipe = ref.read(recipeProvider(opened.id)).value ?? opened;
    setState(() => _deleted = recipe);
    ref.read(recipeActionsProvider.notifier).delete(recipe);
    context.go(Routes.recipes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recipe = ref.watch(recipeProvider(widget.recipeId));
    return AsyncPage(
      value: switch (_deleted) {
        final deleted? => AsyncData(deleted),
        null => recipe,
      },
      tone: AppPalette.of(context).recipePage,
      notFoundMessage: l10n.recipeNotFound,
      notFoundAction: l10n.recipeToList,
      onNotFoundAction: () => context.go(Routes.recipes),
      onBack: _back,
      onRetry: () => ref.invalidate(recipesProvider),
      builder: (recipe) => _RecipeView(
        recipe: recipe,
        onBack: _back,
        onMenu: () => _openMenu(recipe),
      ),
    );
  }
}

class _RecipeView extends StatefulWidget {
  const _RecipeView({
    required this.recipe,
    required this.onBack,
    required this.onMenu,
  });

  final Recipe recipe;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  State<_RecipeView> createState() => _RecipeViewState();
}

class _RecipeViewState extends State<_RecipeView> {
  static const _buttonHeight = 62.0;

  final _headerKey = GlobalKey();
  int? _servings;

  /// Das Blatt mit den Zutaten liegt unter der Statusleiste.
  var _panelOnTop = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final header = _headerKey.currentContext?.size;
    if (header == null) return false;
    final onTop =
        header.height - notification.metrics.pixels <=
        MediaQuery.paddingOf(context).top;
    if (onTop != _panelOnTop) setState(() => _panelOnTop = onTop);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final padding = MediaQuery.paddingOf(context);
    final recipe = widget.recipe;
    final canCook = recipe.steps.isNotEmpty;
    final bottomInset = math.max(24.0, padding.bottom + 4);
    final servings = recipe.servings == null
        ? null
        : _servings ?? recipe.servings;
    return ColorPage(
      tone: palette.recipePage,
      overlayBackground: _panelOnTop ? palette.page.background : null,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              // Ohne Nachfedern, sonst blitzt unter dem Blatt Grün auf.
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: RecipeHeader(
                    key: _headerKey,
                    recipe: recipe,
                    onBack: widget.onBack,
                    onMenu: widget.onMenu,
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Material(
                    color: palette.page.background,
                    borderRadius: const BorderRadius.vertical(
                      top: AppSheet.radius,
                    ),
                    child: ToneScope(
                      tone: palette.page,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          28,
                          24,
                          bottomInset + (canCook ? _buttonHeight + 28 : 8),
                        ),
                        child: RecipeContent(
                          recipe: recipe,
                          servings: servings,
                          onServingsChanged: (count) =>
                              setState(() => _servings = count),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_panelOnTop)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: padding.top,
              child: ColoredBox(color: palette.page.background),
            ),
          if (canCook)
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomInset,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  shadows: [
                    BoxShadow(
                      color: AppPalette.ink.withValues(alpha: 0.25),
                      offset: const Offset(0, 8),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: PillButton(
                  label: AppLocalizations.of(context).recipeCookNow,
                  style: PillStyle.mustard,
                  height: _buttonHeight,
                  fontSize: 21,
                  onPressed: () => context.push(
                    Routes.cookRecipe(recipe.id, servings: servings),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
