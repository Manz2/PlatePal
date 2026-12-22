import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/buttons.dart';

/// Fragt vor dem Löschen des Rezepts [title].
Future<bool> showDeleteRecipeSheet(
  BuildContext context, {
  required String title,
}) async {
  final l10n = AppLocalizations.of(context);
  final delete = await showAppSheet<bool>(
    context,
    title: l10n.recipeDeleteTitle(title),
    builder: (context) => [
      Text(l10n.recipeDeleteMessage, style: AppText.body),
      PillButton(
        label: l10n.recipeDeleteConfirm,
        style: PillStyle.danger,
        onPressed: () => Navigator.pop(context, true),
      ),
      PillButton(
        label: l10n.recipeKeep,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
  );
  return delete ?? false;
}
