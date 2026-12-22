import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/photo_failure_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/notice.dart';
import '../application/import_photos.dart';

/// Tab „Neu“: abfotografieren, aus der Galerie, per Link oder selbst schreiben.
class NewRecipeScreen extends ConsumerStatefulWidget {
  const NewRecipeScreen({super.key});

  @override
  ConsumerState<NewRecipeScreen> createState() => _NewRecipeScreenState();
}

class _NewRecipeScreenState extends ConsumerState<NewRecipeScreen> {
  Failure? _failure;
  var _picking = false;

  Future<void> _import(Future<bool> Function() pick) async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _failure = null;
    });
    var picked = false;
    Failure? failure;
    try {
      picked = await pick();
    } on Failure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _picking = false;
      _failure = failure;
    });
    if (picked) unawaited(context.push(Routes.importPhoto));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = ref.read(importPhotosProvider.notifier);
    return ColorPage(
      tone: AppPalette.tomato,
      child: ScrollableFill(
        bottomInset: ScrollableFill.navBarInset,
        top: Padding(
          padding: const EdgeInsets.fromLTRB(24, 17, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.newTitle, style: AppText.title()),
              ),
              const SizedBox(height: 22),
              Center(
                child: _CameraPlate(
                  onPressed: () => unawaited(_import(photos.fromCamera)),
                ),
              ),
            ],
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (_failure case final failure?)
                Notice(message: photoFailureText(l10n, failure)),
              for (final (icon, label, onPressed) in [
                (
                  AppIcons.camera,
                  l10n.newGallery,
                  () => unawaited(_import(photos.fromGallery)),
                ),
                (
                  AppIcons.link,
                  l10n.newLink,
                  () => unawaited(context.push(Routes.importLink)),
                ),
                (
                  AppIcons.pen,
                  l10n.newWrite,
                  () => unawaited(context.push(Routes.createRecipe)),
                ),
              ])
                PillButton(
                  label: label,
                  icon: icon,
                  style: PillStyle.outline,
                  alignStart: true,
                  height: 62,
                  onPressed: onPressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Großer weißer Teller mit Ring, der die Kamera öffnet.
class _CameraPlate extends StatelessWidget {
  const _CameraPlate({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      button: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 348),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppPalette.tomato.foreground, width: 2),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: AppPalette.white,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.all(32),
                // Bei großer Schrift bleibt der Text im Kreis.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: scaler.scale(256),
                    child: ToneScope(
                      tone: const Tone(AppPalette.white, AppPalette.ink),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 12,
                        children: [
                          const AppIcon(
                            AppIcons.camera,
                            size: 72,
                            strokeWidth: 1.6,
                          ),
                          Text(
                            l10n.newPhoto,
                            textAlign: TextAlign.center,
                            style: AppText.section(28).copyWith(height: 1.05),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: scaler.scale(220),
                            ),
                            child: Text(
                              l10n.newPhotoHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
