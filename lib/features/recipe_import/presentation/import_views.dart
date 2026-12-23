import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/plate.dart';
import '../../../shared/widgets/turning_ring.dart';
import '../application/recipe_import.dart';

/// Verlässt den Import; ohne Seite davor geht es zum Tab „Neu“.
void leaveImport(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.newRecipe);

/// Hostname zum Anzeigen, ohne `www.`.
String displayHost(Uri url) =>
    Uri.decodeComponent(url.host).replaceFirst(RegExp(r'^www\.'), '');

/// Rote Seite mit Titel, Bild in der Mitte und Text mit Knöpfen darunter.
class ImportPage extends StatelessWidget {
  const ImportPage({
    required this.title,
    required this.picture,
    required this.message,
    required this.actions,
    this.messageBelowPicture = false,
    super.key,
  });

  final String title;
  final Widget picture;
  final String message;
  final List<Widget> actions;

  /// Der Text steht direkt unter dem Bild statt über den Knöpfen.
  final bool messageBelowPicture;

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: AppPalette.tomato,
    child: ScrollableFill(
      top: Padding(
        padding: const EdgeInsets.fromLTRB(24, 17, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(title, style: AppText.title())),
            const SizedBox(height: 38),
            Center(child: picture),
            if (messageBelowPicture) ...[
              const SizedBox(height: 30),
              _message(),
            ],
          ],
        ),
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (!messageBelowPicture)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _message(),
              ),
            ...actions,
          ],
        ),
      ),
    ),
  );

  Widget _message() =>
      Semantics(liveRegion: true, child: Text(message, style: AppText.body));
}

/// Der Import läuft: Teller im drehenden Ring, darunter „Abbrechen“.
class ImportRunningPage extends StatelessWidget {
  const ImportRunningPage({
    required this.title,
    required this.message,
    required this.onCancel,
    required this.child,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback onCancel;

  /// Inhalt des Tellers.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ring = math.min(352.0, MediaQuery.sizeOf(context).width - 48);
    return ImportPage(
      title: title,
      message: message,
      messageBelowPicture: true,
      picture: TurningRing(
        size: ring,
        child: Container(
          width: ring - 32,
          height: ring - 32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppPalette.white,
            shape: BoxShape.circle,
          ),
          child: ToneScope(
            tone: const Tone(AppPalette.white, AppPalette.ink),
            child: child,
          ),
        ),
      ),
      actions: [
        PillButton(
          label: AppLocalizations.of(context).cancel,
          style: PillStyle.outline,
          onPressed: onCancel,
        ),
      ],
    );
  }
}

/// Text und Bild zu einem gescheiterten Import.
class ImportFailedPage extends StatelessWidget {
  const ImportFailedPage({
    required this.kind,
    required this.failure,
    required this.unreadable,
    required this.onRetry,
    required this.onChange,
    required this.onWrite,
    this.onGallery,
    this.onScreenshot,
    super.key,
  });

  final ImportKind kind;
  final Failure failure;

  /// Was nicht zu lesen war: das Foto oder die Webseite.
  final Widget unreadable;

  final VoidCallback onRetry;

  /// Neues Foto machen oder Link ändern.
  final VoidCallback onChange;
  final VoidCallback onWrite;

  /// Nur beim Foto.
  final VoidCallback? onGallery;

  /// Nur beim Link.
  final VoidCallback? onScreenshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPhoto = kind == ImportKind.photo;
    final reason = switch (failure) {
      ImportFailure(:final reason) => reason,
      _ => null,
    };
    final (title, message) = switch (failure) {
      ImportFailure(reason: ImportFailureReason.quotaExceeded) => (
        l10n.importQuotaTitle,
        l10n.importQuotaMessage,
      ),
      ImportFailure(reason: ImportFailureReason.unavailable) => (
        l10n.importUnavailableTitle,
        l10n.importUnavailableMessage,
      ),
      ImportFailure(reason: ImportFailureReason.pageUnreachable)
          when !isPhoto =>
        (l10n.importLinkUnreachableTitle, l10n.importLinkUnreachableMessage),
      ImportFailure(reason: ImportFailureReason.noRecipe) =>
        isPhoto
            ? (l10n.importPhotoFailedTitle, l10n.importPhotoFailedMessage)
            : (l10n.importLinkFailedTitle, l10n.importLinkFailedMessage),
      NetworkFailure() => (l10n.importOfflineTitle, l10n.errorNetwork),
      _ => (l10n.importFailedTitle, l10n.errorUnexpected),
    };
    final icon = switch (failure) {
      ImportFailure(reason: ImportFailureReason.quotaExceeded) =>
        AppIcons.timer,
      NetworkFailure() => AppIcons.offline,
      _ => AppIcons.plate,
    };
    final sourceIsTheProblem =
        reason == ImportFailureReason.noRecipe ||
        reason == ImportFailureReason.pageUnreachable;
    final write = PillButton(
      label: l10n.newWrite,
      style: PillStyle.outline,
      onPressed: onWrite,
    );
    return ImportPage(
      title: title,
      message: message,
      picture: sourceIsTheProblem
          ? unreadable
          : EmptyPlate(
              size: 290,
              child: AppIcon(icon, size: 76, strokeWidth: 1.6),
            ),
      actions: switch (reason) {
        ImportFailureReason.quotaExceeded => [
          PillButton(
            label: l10n.newWrite,
            icon: AppIcons.pen,
            style: PillStyle.white,
            onPressed: onWrite,
          ),
          PillButton(
            label: l10n.close,
            style: PillStyle.outline,
            onPressed: () => leaveImport(context),
          ),
        ],
        _ when sourceIsTheProblem && isPhoto => [
          PillButton(
            label: l10n.importPhotoAgain,
            icon: AppIcons.camera,
            style: PillStyle.white,
            onPressed: onChange,
          ),
          PillButton(
            label: l10n.newGallery,
            style: PillStyle.outline,
            onPressed: onGallery,
          ),
          write,
        ],
        _ when sourceIsTheProblem => [
          PillButton(
            label: l10n.importLinkChange,
            style: PillStyle.white,
            onPressed: onChange,
          ),
          PillButton(
            label: l10n.importLinkScreenshot,
            style: PillStyle.outline,
            onPressed: onScreenshot,
          ),
        ],
        _ => [
          PillButton(
            label: l10n.retry,
            style: PillStyle.white,
            onPressed: onRetry,
          ),
          write,
        ],
      },
    );
  }
}

/// Das gewählte Foto, leicht gedreht wie ein Zettel.
class TiltedPhoto extends StatelessWidget {
  const TiltedPhoto({
    required this.path,
    required this.width,
    required this.height,
    this.blurred = false,
    super.key,
  });

  final String path;
  final double width;
  final double height;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final photo = Image.file(
      File(path),
      fit: BoxFit.cover,
      width: width,
      height: height,
      semanticLabel: AppLocalizations.of(context).importPhotoPreview,
      errorBuilder: (_, _, _) => ColoredBox(
        color: AppPalette.note.background,
        child: Center(
          child: AppIcon(AppIcons.pen, color: AppPalette.note.foreground),
        ),
      ),
    );
    return Transform.rotate(
      angle: -5 * math.pi / 180,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppPalette.note.background,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppPalette.ink.withValues(alpha: 0.25),
              offset: const Offset(0, 8),
              blurRadius: 20,
            ),
          ],
        ),
        child: blurred
            ? ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 4,
                  sigmaY: 4,
                  tileMode: TileMode.clamp,
                ),
                child: photo,
              )
            : photo,
      ),
    );
  }
}

/// Link-Symbol mit Hostname.
class LinkBadge extends StatelessWidget {
  const LinkBadge({
    required this.url,
    required this.iconSize,
    required this.fontSize,
    super.key,
  });

  final Uri url;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      AppIcon(AppIcons.link, size: iconSize, strokeWidth: 1.6),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          displayHost(url),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}
