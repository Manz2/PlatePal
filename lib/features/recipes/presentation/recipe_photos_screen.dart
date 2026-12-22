import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/images/stored_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/async_page.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/message_page.dart';
import '../../../shared/widgets/plate.dart';
import '../application/recipe_providers.dart';
import 'details/recipe_images.dart';

/// Bilder eines Rezepts groß, zum Blättern und Zoomen.
class RecipePhotosScreen extends ConsumerWidget {
  const RecipePhotosScreen({
    required this.recipeId,
    this.initialIndex = 0,
    super.key,
  });

  static const _tone = Tone(AppPalette.ink, AppPalette.white);

  final String recipeId;

  /// Stelle in [recipeImages].
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void close() =>
        context.canPop() ? context.pop() : context.go(Routes.recipe(recipeId));
    return AsyncPage(
      value: ref.watch(recipeProvider(recipeId)),
      tone: _tone,
      notFoundMessage: l10n.recipeNotFound,
      notFoundAction: l10n.recipeToList,
      onNotFoundAction: () => context.go(Routes.recipes),
      onBack: close,
      onRetry: () => ref.invalidate(recipesProvider),
      builder: (recipe) {
        final images = recipeImages(recipe);
        if (images.isEmpty) {
          return MessagePage(
            tone: _tone,
            icon: AppIcons.camera,
            message: l10n.recipePhotosEmpty,
            backIcon: AppIcons.close,
            backLabel: l10n.close,
            onBack: close,
          );
        }
        return ColorPage(
          tone: _tone,
          child: _Gallery(
            images: images,
            initialIndex: initialIndex,
            onClose: close,
          ),
        );
      },
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.images,
    required this.initialIndex,
    required this.onClose,
  });

  final List<StoredImage> images;
  final int initialIndex;
  final VoidCallback onClose;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  late int _index = widget.initialIndex.clamp(0, widget.images.length - 1);
  late final _controller = PageController(initialPage: _index);
  var _zoomed = false;
  var _pointers = 0;

  /// Beim Zoomen und Verschieben darf nichts umblättern.
  bool get _locked => _zoomed || _pointers > 1;

  @override
  void didUpdateWidget(_Gallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Ein anderes Gerät hat ein Bild entfernt.
    if (_index >= widget.images.length) _index = widget.images.length - 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _countPointers(int change) =>
      setState(() => _pointers = (_pointers + change).clamp(0, 10));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = l10n.photoPosition(_index + 1, widget.images.length);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 9, 20, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: AppIcons.close,
                label: l10n.close,
                onPressed: widget.onClose,
                background: AppPalette.white,
                color: AppPalette.ink,
              ),
            ),
          ),
          Expanded(
            child: Listener(
              onPointerDown: (_) => _countPointers(1),
              onPointerUp: (_) => _countPointers(-1),
              onPointerCancel: (_) => _countPointers(-1),
              child: PageView.builder(
                controller: _controller,
                physics: _locked ? const NeverScrollableScrollPhysics() : null,
                itemCount: widget.images.length,
                onPageChanged: (index) => setState(() {
                  _index = index;
                  _zoomed = false;
                }),
                itemBuilder: (context, index) => _ZoomableImage(
                  key: ValueKey(widget.images[index].path),
                  path: widget.images[index].path,
                  label: l10n.photoPosition(index + 1, widget.images.length),
                  onZoomChanged: (zoomed) {
                    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            child: ExcludeSemantics(
              child: Text(
                position,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({
    required this.path,
    required this.label,
    required this.onZoomChanged,
    super.key,
  });

  final String path;
  final String label;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _transform,
    maxScale: 5,
    onInteractionEnd: (_) =>
        widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01),
    child: StoredImageView(
      path: widget.path,
      fit: BoxFit.contain,
      semanticLabel: widget.label,
    ),
  );
}
