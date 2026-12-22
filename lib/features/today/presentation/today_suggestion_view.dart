import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/page_states.dart';
import '../../../shared/widgets/plate.dart';
import '../../recipes/domain/recipe.dart';

/// Vorschlag mit großem Teller in der Farbe des Rezepts.
class TodaySuggestionView extends StatelessWidget {
  const TodaySuggestionView({
    required this.recipe,
    required this.tone,
    required this.onNext,
    super.key,
  });

  final Recipe recipe;
  final Tone tone;

  /// `null`, wenn es nichts anderes gibt.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 420);
    final safe = MediaQuery.paddingOf(context);
    return TweenAnimationBuilder(
      tween: ColorTween(end: tone.background),
      duration: duration,
      builder: (context, color, child) => ColorPage(
        tone: Tone(color!, tone.foreground),
        overlayBackground: tone.background,
        child: child!,
      ),
      child: ScrollableFill(
        // Bis 20 dp liegt der untere Rand schon im Platz für die Leiste.
        bottomInset: ScrollableFill.navBarInset - math.min(safe.bottom, 20),
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: [
            PageTitle(AppLocalizations.of(context).todayTitle),
            _SwitchingPlate(recipe: recipe, duration: duration, safe: safe),
          ],
        ),
        bottom: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              AnimatedSwitcher(
                duration: duration,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    // Der alte Text darf die Höhe nicht mehr bestimmen.
                    for (final child in previous)
                      Positioned(left: 0, right: 0, bottom: 0, child: child),
                    ?current,
                  ],
                ),
                child: _Description(recipe: recipe, key: ValueKey(recipe.id)),
              ),
              _Actions(recipe: recipe, tone: tone, onNext: onNext),
            ],
          ),
        ),
      ),
    );
  }
}

/// Teller, der rechts aus dem Schirm ragt. Beim Wechsel rollt der neue herein.
class _SwitchingPlate extends StatelessWidget {
  const _SwitchingPlate({
    required this.recipe,
    required this.duration,
    required this.safe,
  });

  final Recipe recipe;
  final Duration duration;

  /// Ränder des Schirms; hier unten hat `SafeArea` sie schon verbraucht.
  final EdgeInsets safe;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final text = MediaQuery.textScalerOf(context);
    // Was neben dem Teller Platz braucht: Titel, zwei Zeilen Name, zwei Zeilen
    // Beschreibung, Knöpfe, Abstände und Leiste.
    final reserved =
        safe.vertical + text.scale(40) + text.scale(32) * 2.1 + 280;
    final size = math.min(
      screen.width * 1.05,
      math.max(180.0, screen.height - reserved),
    );
    return SizedBox(
      height: size,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.9, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Stack(
          key: ValueKey(recipe.id),
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: screen.width - size * 0.868,
              top: 0,
              child: GestureDetector(
                // Für Screenreader reicht der Knopf darunter.
                excludeFromSemantics: true,
                onTap: () => context.push(Routes.recipe(recipe.id)),
                child: RecipePlate(cover: recipe.cover, size: size),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.recipe, super.key});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          recipe.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 32,
            height: 1.02,
            letterSpacing: -0.48,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (recipe.description.isNotEmpty)
        Text(
          recipe.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, height: 1.35),
        ),
    ],
  );
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.recipe,
    required this.tone,
    required this.onNext,
  });

  final Recipe recipe;
  final Tone tone;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = AppPalette.of(context).page.background;
    final cook = PillButton(
      label: l10n.todayCook,
      height: 58,
      horizontalPadding: 10,
      // Weiß auf der neutralen Fläche wäre unsichtbar.
      style: tone.background == page ? PillStyle.primary : PillStyle.white,
      onPressed: () => context.push(Routes.recipe(recipe.id)),
    );
    if (onNext == null) return cook;
    final other = PillButton(
      label: l10n.todayOther,
      icon: AppIcons.shuffle,
      height: 58,
      horizontalPadding: 10,
      style: PillStyle.outline,
      onPressed: onNext,
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 290
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [cook, other],
            )
          : Row(
              spacing: 10,
              children: [
                Expanded(flex: 10, child: cook),
                Expanded(flex: 11, child: other),
              ],
            ),
    );
  }
}
