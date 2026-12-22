import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';

enum RecipeMenuAction { edit, delete }

/// Menü eines Rezepts; `null`, wenn es ohne Wahl zugeht.
Future<RecipeMenuAction?> showRecipeMenu(BuildContext context, String title) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet(
    context,
    title: title,
    titleSize: 28,
    builder: (context) => [
      PillButton(
        label: l10n.recipeEdit,
        icon: AppIcons.pen,
        style: PillStyle.field,
        height: 64,
        alignStart: true,
        onPressed: () => Navigator.pop(context, RecipeMenuAction.edit),
      ),
      PillButton(
        label: l10n.recipeDelete,
        icon: AppIcons.trash,
        style: PillStyle.field,
        foreground: AppPalette.of(context).danger,
        height: 64,
        alignStart: true,
        onPressed: () => Navigator.pop(context, RecipeMenuAction.delete),
      ),
      PillButton(
        label: l10n.close,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
