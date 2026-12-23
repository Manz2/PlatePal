import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/photo_failure_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/plate.dart';
import '../application/import_photos.dart';
import '../application/recipe_import.dart';
import '../domain/imported_recipe.dart';
import 'import_views.dart';

/// Liest die ausgewählten Fotos. Ohne Fotos (Aufruf von „Heute“) öffnet sich
/// zuerst die Kamera oder mit [fromGallery] die Galerie.
class PhotoImportScreen extends ConsumerStatefulWidget {
  const PhotoImportScreen({this.fromGallery = false, super.key});

  final bool fromGallery;

  @override
  ConsumerState<PhotoImportScreen> createState() => _PhotoImportScreenState();
}

class _PhotoImportScreenState extends ConsumerState<PhotoImportScreen> {
  final _import = recipeImportProvider(ImportKind.photo);
  Failure? _pickFailure;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_begin()));
  }

  Future<void> _begin() async {
    if (!mounted) return;
    final photos = ref.read(importPhotosProvider);
    if (photos.isEmpty) {
      await _pick(
        (notifier) =>
            widget.fromGallery ? notifier.fromGallery() : notifier.fromCamera(),
        leaveOnCancel: true,
      );
    } else {
      _start();
    }
  }

  void _start() => unawaited(
    ref
        .read(_import.notifier)
        .start(
          ImportSource.photos(ref.read(importPhotosProvider.notifier).take()),
        ),
  );

  Future<void> _pick(
    Future<bool> Function(ImportPhotos photos) pick, {
    bool leaveOnCancel = false,
  }) async {
    try {
      final picked = await pick(ref.read(importPhotosProvider.notifier));
      if (!mounted) return;
      if (picked) {
        setState(() => _pickFailure = null);
        _start();
      } else if (leaveOnCancel) {
        leaveImport(context);
      }
    } on Failure catch (failure) {
      if (mounted) setState(() => _pickFailure = failure);
    }
  }

  void _write() => context.pushReplacement(Routes.createRecipe);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(_import, (_, next) {
      if (next is ImportDone) context.pushReplacement(Routes.createRecipe);
    });
    if (_pickFailure case final failure?) {
      return ImportPage(
        title: l10n.importFailedTitle,
        message: photoFailureText(l10n, failure),
        picture: const EmptyPlate(
          size: 290,
          child: AppIcon(AppIcons.camera, size: 76, strokeWidth: 1.6),
        ),
        actions: [
          PillButton(
            label: l10n.newGallery,
            icon: AppIcons.camera,
            style: PillStyle.white,
            onPressed: () =>
                unawaited(_pick((notifier) => notifier.fromGallery())),
          ),
          PillButton(
            label: l10n.newWrite,
            style: PillStyle.outline,
            onPressed: _write,
          ),
        ],
      );
    }
    final state = ref.watch(_import);
    if (state case ImportFailed(:final source, :final failure)) {
      return ImportFailedPage(
        kind: ImportKind.photo,
        failure: failure,
        unreadable: TiltedPhoto(
          path: _firstPhoto(source)!,
          width: 196,
          height: 236,
          blurred: true,
        ),
        onRetry: () => unawaited(ref.read(_import.notifier).retry()),
        onChange: () => unawaited(_pick((notifier) => notifier.fromCamera())),
        onGallery: () => unawaited(_pick((notifier) => notifier.fromGallery())),
        onWrite: _write,
      );
    }
    final path = switch (state) {
      ImportRunning(:final source) ||
      ImportDone(:final source) => _firstPhoto(source),
      _ => null,
    };
    return ImportRunningPage(
      title: l10n.importPhotoTitle,
      message: l10n.importPhotoMessage,
      onCancel: () {
        ref.read(_import.notifier).cancel();
        leaveImport(context);
      },
      child: path == null
          ? const AppIcon(AppIcons.camera, size: 84, strokeWidth: 1.6)
          : TiltedPhoto(path: path, width: 156, height: 184),
    );
  }

  static String? _firstPhoto(ImportSource source) => switch (source) {
    PhotoSource(:final localPaths) => localPaths.first,
    LinkSource() => null,
  };
}
