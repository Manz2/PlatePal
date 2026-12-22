import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../application/recipe_list_pending.dart';

/// Pille „2 Änderungen warten auf Netz“; öffnet das Blatt mit der Liste.
class PendingPill extends StatelessWidget {
  const PendingPill({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final tone = AppPalette.of(context).primaryAction;
    return Semantics(
      button: true,
      liveRegion: true,
      child: Material(
        color: tone.background,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(_showPendingSheet(context)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  AppIcon(AppIcons.cloud, color: tone.foreground),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).pendingCount(count),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: tone.foreground,
                      ),
                    ),
                  ),
                  AppIcon(AppIcons.next, size: 20, color: tone.foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showPendingSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context,
    title: l10n.pendingTitle,
    builder: (context) => [
      Text(l10n.pendingMessage, style: AppText.body),
      const _PendingList(),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: PillButton(
          label: l10n.pendingOk,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    ],
  );
}

class _PendingList extends ConsumerWidget {
  const _PendingList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final field = AppPalette.of(context).field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (:recipe, :changed, :images) in ref.watch(
          pendingRecipesProvider,
        ))
          MergeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: field, width: 2)),
              ),
              child: Row(
                spacing: 14,
                children: [
                  const AppIcon(AppIcons.cloud, size: 26),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final line in [
                          if (changed) l10n.pendingRecipe,
                          if (images) l10n.pendingPhotos,
                        ])
                          Text(
                            line,
                            style: const TextStyle(fontSize: 19, height: 1.25),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
