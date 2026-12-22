import 'package:material_ui/material_ui.dart';

import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/pill_field.dart';
import '../domain/user_profile.dart';

/// Sprachnamen stehen in beiden ARB-Dateien in ihrer eigenen Sprache.
String languageName(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.system => l10n.profileLanguageSystem,
      AppLanguage.de => l10n.languageGerman,
      AppLanguage.en => l10n.languageEnglish,
    };

enum PhotoChoice { camera, gallery, remove }

Future<PhotoChoice?> showPhotoSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<PhotoChoice>(
    context,
    title: l10n.profileChangePhoto,
    builder: (context) {
      Widget entry(
        PhotoChoice choice,
        AppIcons icon,
        String label, [
        Color? color,
      ]) => PillButton(
        label: label,
        icon: icon,
        style: PillStyle.field,
        height: 64,
        alignStart: true,
        foreground: color,
        onPressed: () => Navigator.pop(context, choice),
      );
      return [
        entry(PhotoChoice.camera, AppIcons.camera, l10n.editorTakePhoto),
        entry(PhotoChoice.gallery, AppIcons.book, l10n.editorPickPhoto),
        if (hasPhoto)
          entry(
            PhotoChoice.remove,
            AppIcons.trash,
            l10n.profileRemovePhoto,
            AppPalette.of(context).danger,
          ),
        PillButton(
          label: l10n.close,
          style: PillStyle.outline,
          onPressed: () => Navigator.pop(context),
        ),
      ];
    },
  );
}

/// Liefert den neuen Namen oder `null`.
Future<String?> showNameSheet(BuildContext context, String name) =>
    showAppSheet<String>(
      context,
      title: AppLocalizations.of(context).nameEditTitle,
      builder: (_) => [_NameForm(initial: name)],
    );

class _NameForm extends StatefulWidget {
  const _NameForm({required this.initial});

  final String initial;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _controller = TextEditingController(text: widget.initial);
  var _missing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        PillField(
          label: l10n.nameLabel,
          controller: _controller,
          autofocus: true,
          maxLength: UserProfile.maxNameLength,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          error: _missing ? l10n.nameRequired : null,
          onChanged: (_) {
            if (_missing) setState(() => _missing = false);
          },
          onSubmitted: (_) => _save(),
        ),
        PillButton(label: l10n.nameSave, onPressed: _save),
      ],
    );
  }
}

Future<AppLanguage?> showLanguageSheet(
  BuildContext context,
  AppLanguage selected,
) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<AppLanguage>(
    context,
    title: l10n.profileLanguage,
    builder: (context) => [
      for (final language in AppLanguage.values)
        _Option(
          label: languageName(l10n, language),
          selected: language == selected,
          onTap: () => Navigator.pop(context, language),
        ),
    ],
  );
}

/// Eintrag einer Einfachauswahl mit Haken.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tone = selected
        ? palette.accent
        : Tone(palette.field, palette.page.foreground);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: tone.background,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppText.button.copyWith(color: tone.foreground),
                    ),
                  ),
                  if (selected)
                    AppIcon(
                      AppIcons.check,
                      size: 26,
                      strokeWidth: 3,
                      color: tone.foreground,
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

/// `true`, wenn trotz offener Änderungen abgemeldet werden soll.
Future<bool> showUnsyncedSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showAppSheet<bool>(
    context,
    title: l10n.signOutUnsyncedTitle,
    builder: (context) => [
      Text(l10n.signOutUnsyncedMessage, style: AppText.body),
      const SizedBox(height: 0),
      PillButton(
        label: l10n.signOutConfirm,
        style: PillStyle.danger,
        onPressed: () => Navigator.pop(context, true),
      ),
      PillButton(
        label: l10n.signOutStay,
        style: PillStyle.outline,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
  );
  return confirmed ?? false;
}
