import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/images/image_store.dart';
import '../../core/images/stored_image.dart';
import '../app_palette.dart';
import 'app_icon.dart';

/// Weißer Teller mit rundem Inhalt.
class Plate extends StatelessWidget {
  const Plate({required this.size, required this.child, this.rim, super.key});

  final double size;
  final double? rim;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(rim ?? (size / 26).clamp(4, 20)),
    decoration: BoxDecoration(
      color: AppPalette.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: AppPalette.ink.withValues(alpha: 0.28),
          offset: Offset(0, size / 24),
          blurRadius: size / 10,
        ),
      ],
    ),
    child: ClipOval(child: child),
  );
}

/// Teller mit dem Titelbild eines Rezepts. Ohne Bild bleibt der Teller leer.
class RecipePlate extends StatelessWidget {
  const RecipePlate({required this.cover, required this.size, super.key});

  final StoredImage? cover;
  final double size;

  @override
  Widget build(BuildContext context) => Plate(
    size: size,
    child: switch (cover) {
      final cover? => StoredImageView(
        // Bis 200 dp reicht die Vorschau mit 400 px.
        path: size > 200 ? cover.path : cover.thumbPath,
      ),
      null => _PlateGround(iconSize: size * 0.32),
    },
  );
}

class _PlateGround extends StatelessWidget {
  const _PlateGround({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFFDDD8D2), width: 2),
    ),
    child: Center(
      child: AppIcon(
        AppIcons.plate,
        size: iconSize,
        color: const Color(0xFFB9B2AA),
        strokeWidth: 1.5,
      ),
    ),
  );
}

/// Leerer Teller mit Text oder Icon für leere Zustände und Fehler.
class EmptyPlate extends StatelessWidget {
  const EmptyPlate({
    required this.size,
    required this.child,
    this.color = AppPalette.white,
    this.ringColor = const Color(0xFFDDD8D2),
    super.key,
  });

  final double size;
  final Color color;
  final Color ringColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size / 8),
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: AppPalette.ink.withValues(alpha: 0.25),
          offset: const Offset(0, 14),
          blurRadius: 34,
        ),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 2),
      ),
      child: DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppPalette.ink,
          fontSize: 21,
          height: 1.15,
          fontWeight: FontWeight.w700,
        ),
        child: IconTheme.merge(
          data: const IconThemeData(color: AppPalette.ink),
          child: child,
        ),
      ),
    ),
  );
}

/// Bild aus Cloud Storage oder von diesem Gerät. Füllt den verfügbaren Platz.
class StoredImageView extends ConsumerWidget {
  const StoredImageView({
    required this.path,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    super.key,
  });

  final String path;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(imageFileProvider(path));
    return switch (file) {
      AsyncData(:final value) => Image.file(
        value,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const _MissingImage(),
      ),
      AsyncError() => const _MissingImage(),
      _ => const ColoredBox(color: Color(0xFFEFEDEA)),
    };
  }
}

class _MissingImage extends StatelessWidget {
  const _MissingImage();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFFEFEDEA),
    child: Center(
      child: AppIcon(AppIcons.plate, size: 32, color: Color(0xFFB9B2AA)),
    ),
  );
}
