import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/color_page.dart';
import '../../../../shared/widgets/plate.dart';
import '../../../../shared/widgets/recipe_text_scale.dart';
import '../../../recipes/domain/recipe.dart';
import '../../application/cooking_timer_notifier.dart';
import 'cooking_step_page.dart';
import 'timer_bar.dart';

/// Die Schritte eines Rezepts zum Blättern, darunter Timer und Knöpfe.
class CookingView extends ConsumerStatefulWidget {
  const CookingView({
    required this.recipe,
    required this.servings,
    required this.onLeave,
    super.key,
  });

  final Recipe recipe;
  final int? servings;
  final VoidCallback onLeave;

  @override
  ConsumerState<CookingView> createState() => _CookingViewState();
}

class _CookingViewState extends ConsumerState<CookingView> {
  static const _headerHeight = 89.0;
  static const _buttonHeight = 76.0;

  final _controller = PageController();
  var _index = 0;

  @override
  void initState() {
    super.initState();
    // Provider dürfen sich erst nach dem Aufbau ändern.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(cookingTimerProvider.notifier).clearStale();
    });
  }

  @override
  void didUpdateWidget(CookingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Ein anderes Gerät hat Schritte entfernt.
    _index = math.min(_index, widget.recipe.steps.length - 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
      return;
    }
    unawaited(
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: AppPalette.of(context).mustardPage,
    child: LayoutBuilder(builder: _buildLayout),
  );

  Widget _buildLayout(BuildContext context, BoxConstraints constraints) {
    final l10n = AppLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);
    final size = constraints.biggest;
    final steps = widget.recipe.steps;
    final last = _index == steps.length - 1;
    final bottomInset = math.max(28.0, padding.bottom + 8);

    final plateSize = math.min(330.0, size.height * 0.39);
    final plateBottom = bottomInset + _buttonHeight - 12;
    final roomAbovePlate =
        size.height - plateBottom - plateSize - padding.top - _headerHeight;

    return RecipeTextScale(
      child: Builder(
        builder: (recipeContext) {
          final showPlate =
              widget.recipe.cover != null &&
              CookingStepPage.textHeight(
                    recipeContext,
                    steps[_index],
                    size.width - 48,
                  ) <=
                  roomAbovePlate;
          // Knöpfe und Timer folgen nur der Schriftgröße des Handys.
          return MediaQuery(
            data: MediaQuery.of(context),
            child: Stack(
              children: [
                if (widget.recipe.cover != null)
                  Positioned(
                    right: -plateSize * 150 / 330,
                    bottom: plateBottom,
                    child: AnimatedOpacity(
                      opacity: showPlate ? 1 : 0,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: RecipePlate(
                        cover: widget.recipe.cover,
                        size: plateSize,
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, padding.top + 9, 20, 0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: _headerHeight - 9,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RoundIconButton(
                                icon: AppIcons.close,
                                label: l10n.cookClose,
                                onPressed: widget.onLeave,
                                background: AppPalette.white,
                                color: AppPalette.ink,
                              ),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  l10n.cookStep(_index + 1, steps.length),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: steps.length,
                        onPageChanged: (index) =>
                            setState(() => _index = index),
                        itemBuilder: (_, index) => CookingStepPage(
                          recipe: widget.recipe,
                          servings: widget.servings,
                          step: steps[index],
                          besidePlate: showPlate,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: TimerBar(step: steps[_index]),
                    ),
                    SizedBox(
                      height: ((size.height - 640) * 0.25 + 15).clamp(15, 66),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset),
                      child: Row(
                        spacing: 10,
                        children: [
                          RoundIconButton(
                            icon: AppIcons.back,
                            label: l10n.cookPrevious,
                            size: _buttonHeight,
                            iconSize: 30,
                            outlined: true,
                            onPressed: _index == 0
                                ? null
                                : () => _goTo(_index - 1),
                          ),
                          Expanded(
                            child: PillButton(
                              label: last ? l10n.cookDone : l10n.cookNext,
                              height: _buttonHeight,
                              fontSize: 26,
                              onPressed: last
                                  ? widget.onLeave
                                  : () => _goTo(_index + 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
