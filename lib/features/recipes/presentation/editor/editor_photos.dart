import 'package:material_ui/material_ui.dart';

import '../../../../core/images/stored_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/plate.dart';
import '../../domain/recipe.dart';

/// Anhänge als Kacheln mit „Bild hinzufügen“ am Ende.
class EditorPhotos extends StatelessWidget {
  const EditorPhotos({
    required this.photos,
    required this.adding,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  static const _size = 100.0;
  static final _radius = BorderRadius.circular(20);

  final List<StoredImage> photos;

  /// Ein Bild wird gerade übernommen.
  final bool adding;
  final VoidCallback onAdd;
  final ValueChanged<StoredImage> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = DefaultTextStyle.of(context).style.color!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (index, photo) in photos.indexed)
          SizedBox.square(
            key: ValueKey(photo.path),
            dimension: _size,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: _radius,
                    child: StoredImageView(
                      path: photo.thumbPath,
                      semanticLabel: l10n.editorPhotoLabel(index + 1),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: _RemoveButton(
                    label: l10n.editorRemovePhoto(index + 1),
                    onPressed: () => onRemove(photo),
                  ),
                ),
              ],
            ),
          ),
        if (photos.length < Recipe.maxAttachments)
          Semantics(
            button: true,
            enabled: !adding,
            label: l10n.editorAddPhoto,
            child: Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: _radius,
                side: BorderSide(color: color, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: adding ? null : onAdd,
                child: SizedBox.square(
                  dimension: _size,
                  child: Center(
                    child: adding
                        ? const AddingIndicator()
                        : const AppIcon(AppIcons.plus, size: 30),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kleiner Kreis in der Ecke, aber mit voller Tippfläche.
class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: const SizedBox.square(
        dimension: 48,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppPalette.white,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 32,
              child: Center(
                child: AppIcon(
                  AppIcons.close,
                  size: 16,
                  color: AppPalette.ink,
                  strokeWidth: 2.5,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Ladekreis, während ein Bild übernommen wird.
class AddingIndicator extends StatelessWidget {
  const AddingIndicator({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 40,
    child: CircularProgressIndicator(
      value: MediaQuery.disableAnimationsOf(context) ? 0.3 : null,
      color: AppPalette.mustard.background,
      strokeWidth: 5,
      semanticsLabel: AppLocalizations.of(context).loading,
    ),
  );
}
