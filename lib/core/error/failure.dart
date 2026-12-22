import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Grund eines [ImportFailure].
enum ImportFailureReason {
  /// Tageslimit erreicht.
  quotaExceeded,

  /// Auf Foto oder Seite steht kein Rezept.
  noRecipe,

  /// Die Seite lässt sich nicht laden.
  pageUnreachable,

  /// Der KI-Dienst antwortet nicht oder antwortet unbrauchbar.
  unavailable,
}

/// Fachlicher Fehler, den Repositories statt Paket-Exceptions werfen.
///
/// Höhere Schichten fangen nur [Failure], nie Firebase-Exceptions.
/// Siehe docs/architecture/07-error-handling-and-observability.md.
@freezed
sealed class Failure with _$Failure implements Exception {
  /// Keine Verbindung, Timeout.
  const factory Failure.network() = NetworkFailure;

  /// Rezept oder Bild existiert nicht.
  const factory Failure.notFound() = NotFoundFailure;

  /// `permission-denied` aus Firestore oder Storage.
  const factory Failure.permission() = PermissionFailure;

  /// `FirebaseAuthException` mit ihrem Code.
  const factory Failure.auth(String code) = AuthFailure;

  /// KI-Import aus Foto oder Link.
  const factory Failure.recipeImport(ImportFailureReason reason) =
      ImportFailure;

  /// Alles andere; wird an Crashlytics gemeldet.
  const factory Failure.unexpected(Object error, StackTrace stackTrace) =
      UnexpectedFailure;
}
