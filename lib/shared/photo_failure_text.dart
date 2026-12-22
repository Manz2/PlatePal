import '../core/error/failure.dart';
import '../l10n/app_localizations.dart';

/// Text zu einem Fehler von Kamera, Galerie oder Bildübernahme.
String photoFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      PermissionFailure() => l10n.photoAccessDenied,
      _ => l10n.editorPhotoFailed,
    };
