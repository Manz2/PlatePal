import 'package:material_ui/material_ui.dart';

import '../../../../core/images/stored_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/color_page.dart';
import '../../../../shared/widgets/plate.dart';
import 'editor_photos.dart';

/// Roter Kopf mit dem Titelbild auf dem Teller oder „Foto hinzufügen“.
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    required this.cover,
    required this.adding,
    required this.onClose,
    required this.onCover,
    super.key,
  });

  final StoredImage? cover;

  /// Ein Bild wird gerade übernommen.
  final bool adding;
  final VoidCallback onClose;
  final VoidCallback onCover;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final cover = this.cover;
    return SizedBox(
      height: top + (cover == null ? 183 : 223),
      child: ClipRect(
        child: ColoredBox(
          color: AppPalette.of(context).editorHeader.background,
          child: Stack(
            children: [
              Positioned(
                top: top + (cover == null ? 9 : 17),
                left: 0,
                right: 0,
                // Der Teller ragt unten über den Kopf hinaus.
                height: 300,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: cover == null
                      ? _AddCover(adding: adding, onPressed: onCover)
                      : GestureDetector(
                          excludeFromSemantics: true,
                          onTap: onCover,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              RecipePlate(cover: cover, size: 300),
                              if (adding) const AddingIndicator(),
                            ],
                          ),
                        ),
                ),
              ),
              Positioned(
                top: top + 9,
                left: 20,
                child: _button(AppIcons.close, l10n.editorDiscard, onClose),
              ),
              if (cover != null)
                Positioned(
                  top: top + 9,
                  right: 20,
                  child: _button(
                    AppIcons.camera,
                    l10n.editorChangeCover,
                    onCover,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _button(AppIcons icon, String label, VoidCallback onPressed) =>
      RoundIconButton(
        icon: icon,
        label: label,
        background: AppPalette.white,
        color: AppPalette.ink,
        onPressed: onPressed,
      );
}

class _AddCover extends StatelessWidget {
  const _AddCover({required this.adding, required this.onPressed});

  final bool adding;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: AppPalette.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: adding ? null : onPressed,
        child: SizedBox.square(
          dimension: 240,
          child: ToneScope(
            tone: const Tone(AppPalette.white, AppPalette.ink),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 44, 36, 66),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: Column(
                  spacing: 8,
                  children: [
                    if (adding)
                      const AddingIndicator()
                    else
                      const AppIcon(
                        AppIcons.camera,
                        size: 48,
                        strokeWidth: 1.7,
                      ),
                    Text(
                      AppLocalizations.of(context).editorAddCover,
                      style: AppText.button.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
