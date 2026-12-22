import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/buttons.dart';

/// Fragt vor dem Verlust von Eingaben. `true` heißt verwerfen.
Future<bool> showDiscardSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final discard = await showAppSheet<bool>(
    context,
    title: l10n.editorDiscardTitle,
    builder: (context) => [
      Text(l10n.editorDiscardMessage, style: AppText.body),
      const SizedBox(height: 0),
      PillButton(
        label: l10n.editorContinue,
        onPressed: () => Navigator.pop(context, false),
      ),
      PillButton(
        label: l10n.editorDiscard,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
  return discard ?? false;
}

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
      const SizedBox(height: 0),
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

enum PhotoChoice { camera, gallery, remove }

/// Woher ein Bild kommt. [canRemove] bietet zusätzlich „Foto entfernen“ an.
Future<PhotoChoice?> showPhotoSheet(
  BuildContext context, {
  required String title,
  bool canRemove = false,
}) {
  final l10n = AppLocalizations.of(context);
  final danger = AppPalette.of(context).danger;
  return showAppSheet<PhotoChoice>(
    context,
    title: title,
    builder: (context) => [
      for (final (choice, icon, label) in [
        (PhotoChoice.camera, AppIcons.camera, l10n.editorTakePhoto),
        (PhotoChoice.gallery, AppIcons.plus, l10n.editorPickPhoto),
        if (canRemove)
          (PhotoChoice.remove, AppIcons.trash, l10n.editorRemoveCover),
      ])
        PillButton(
          label: label,
          icon: icon,
          style: PillStyle.field,
          height: 64,
          alignStart: true,
          foreground: choice == PhotoChoice.remove ? danger : null,
          onPressed: () => Navigator.pop(context, choice),
        ),
      PillButton(
        label: l10n.close,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
