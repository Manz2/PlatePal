import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/plate.dart';

/// Rundes Profilbild mit Kamera-Zeichen. Ohne Bild steht der Anfangsbuchstabe
/// auf Tomatenrot.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.name,
    required this.photoPath,
    required this.onTap,
    this.busy = false,
    super.key,
  });

  final String name;
  final String? photoPath;
  final VoidCallback? onTap;

  /// Ein neues Bild wird gerade übernommen.
  final bool busy;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null && !busy,
    label: AppLocalizations.of(context).profileChangePhoto,
    onTap: busy ? null : onTap,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: busy ? null : onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppPalette.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppPalette.ink.withValues(alpha: 0.2),
                  offset: const Offset(0, 6),
                  blurRadius: 18,
                ),
              ],
            ),
            child: ClipOval(
              child: switch (photoPath) {
                _ when busy => const _Busy(),
                final path? => StoredImageView(path: path),
                null => _Initial(name),
              },
            ),
          ),
          Positioned(
            right: -10,
            bottom: -8,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppPalette.ink,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: AppIcon(
                  AppIcons.camera,
                  size: 20,
                  color: AppPalette.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Initial extends StatelessWidget {
  const _Initial(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppPalette.tomato.background,
    child: Center(
      child: Text(
        name.characters.take(1).toString().toUpperCase(),
        // Der Kreis wächst nicht mit, der Buchstabe deshalb auch nicht.
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: AppPalette.tomato.foreground,
          fontSize: 44,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppPalette.tomato.background,
    child: Center(
      child: SizedBox.square(
        dimension: 32,
        child: CircularProgressIndicator(
          value: MediaQuery.disableAnimationsOf(context) ? 0.3 : null,
          strokeWidth: 3,
          color: AppPalette.tomato.foreground,
        ),
      ),
    ),
  );
}
