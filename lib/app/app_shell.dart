import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../shared/app_palette.dart';
import '../shared/widgets/app_icon.dart';

/// Rahmen der fünf Tabs mit schwebender Navigationsleiste.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Stack(
      children: [
        shell,
        if (!keyboardOpen)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12 + MediaQuery.viewPaddingOf(context).bottom * 0.6,
            child: AppNavBar(
              index: shell.currentIndex,
              onSelected: (index) => shell.goBranch(
                index,
                // Ein Tap auf den aktiven Tab führt an dessen Anfang.
                initialLocation: index == shell.currentIndex,
              ),
            ),
          ),
      ],
    );
  }
}

class AppNavBar extends StatelessWidget {
  const AppNavBar({required this.index, required this.onSelected, super.key});

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final items = [
      (AppIcons.plate, l10n.navToday),
      (AppIcons.book, l10n.navRecipes),
      (AppIcons.plus, l10n.navNew),
      (AppIcons.heart, l10n.navFavorites),
      (AppIcons.profile, l10n.navProfile),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.navLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.navBar.background,
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: AppPalette.ink.withValues(alpha: 0.22),
              offset: const Offset(0, 6),
              blurRadius: 24,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.all(4),
            // Fünf Tabs müssen nebeneinander passen: Schrift höchstens 1,12-fach.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.12,
              child: Row(
                children: [
                  for (final (i, (icon, label)) in items.indexed)
                    Expanded(
                      child: _NavItem(
                        icon: icon,
                        label: label,
                        tone: i == index ? palette.navActive : null,
                        foreground: palette.navBar.foreground,
                        onTap: () => onSelected(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.tone,
    required this.foreground,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;

  /// Gesetzt, wenn der Tab aktiv ist.
  final Tone? tone;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = tone?.foreground ?? foreground;
    return Semantics(
      button: true,
      selected: tone != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Ink(
          height: 60,
          decoration: BoxDecoration(
            color: tone?.background,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              AppIcon(icon, size: 23, color: color),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
