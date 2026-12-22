import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/color_page.dart';
import '../../../../shared/widgets/countdown_line.dart';
import '../../application/recipe_actions.dart';
import '../../domain/recipe.dart';

/// Graues Band an der Stelle eines gelöschten Rezepts mit „Rückgängig“.
class DeletedBand extends ConsumerStatefulWidget {
  const DeletedBand({required this.recipe, super.key});

  static const duration = Duration(seconds: 6);

  final Recipe recipe;

  @override
  ConsumerState<DeletedBand> createState() => _DeletedBandState();
}

class _DeletedBandState extends ConsumerState<DeletedBand>
    with AutomaticKeepAliveClientMixin {
  // Die Frist läuft weiter, auch wenn das Band aus dem Bild scrollt.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(recipeActionsProvider.notifier);
    return ColoredBox(
      color: palette.field,
      child: ToneScope(
        tone: Tone(palette.field, palette.page.foreground),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 20, 0),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.recipesDeleted(widget.recipe.title),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, height: 1.2),
                        ),
                      ),
                    ),
                    // Der Name darf den Knopf nicht verdrängen.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                      ),
                      child: IntrinsicWidth(
                        child: PillButton(
                          label: l10n.undo,
                          height: 52,
                          fontSize: 17,
                          horizontalPadding: 20,
                          onPressed: actions.undoDelete,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CountdownLine(
              duration: DeletedBand.duration,
              onElapsed: actions.dismissDeleted,
            ),
          ],
        ),
      ),
    );
  }
}
