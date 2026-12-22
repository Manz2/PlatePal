import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/firebase/firestore_session.dart';
import '../../../core/images/image_store.dart';
import '../../auth/application/auth_providers.dart';

part 'account_actions.g.dart';

enum SignOutStatus {
  signedOut,

  /// Der Server hat nicht alles bestätigt; die Sitzung läuft weiter.
  unsynced,
  failed,
}

typedef SignOutResult = ({SignOutStatus status, Failure? failure});

/// Wartezeit auf den Server vor dem Abmelden.
@Riverpod(keepAlive: true)
Duration signOutSyncTimeout(Ref ref) => const Duration(seconds: 10);

/// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
///
/// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
/// Profil-Screen beim Ende der Sitzung entfernt.
@riverpod
class AccountActions extends _$AccountActions {
  @override
  bool build() => false;

  /// Wartet auf offene Änderungen und Bilder, schließt die Listener, leert
  /// Offline-Cache und Bilder auf dem Gerät und meldet ab.
  ///
  /// Kommt nicht rechtzeitig alles beim Server an, bleibt die Sitzung bestehen
  /// ([SignOutStatus.unsynced]). Mit [force] wird ohne Abgleich abgemeldet;
  /// ausstehende Änderungen gehen dann verloren.
  Future<SignOutResult> signOut({bool force = false}) async {
    if (state || ref.read(currentUidProvider) == null) {
      return (status: SignOutStatus.failed, failure: null);
    }
    final link = ref.keepAlive();
    state = true;
    final logger = ref.read(appLoggerProvider);
    try {
      // Hängt am Konto: vor dem Schließen der Sitzung lesen.
      final images = ref.read(imageStoreProvider);
      if (!force) {
        try {
          await _waitForSync(images);
        } on Object catch (error, stackTrace) {
          logger.warning(
            'Abgleich vor dem Abmelden fehlgeschlagen',
            error,
            stackTrace,
          );
          return (status: SignOutStatus.unsynced, failure: null);
        }
      }
      final closing = ref.read(sessionClosingProvider.notifier);
      closing.set(closing: true);
      try {
        // Die nutzerbezogenen Provider beenden zuerst ihre Listener.
        await Future<void>.delayed(Duration.zero);
        await _clearDevice(images, logger);
        await ref.read(authRepositoryProvider).signOut();
        await _waitUntilSignedOut(logger);
      } finally {
        closing.set(closing: false);
      }
      return (status: SignOutStatus.signedOut, failure: null);
    } on Failure catch (failure) {
      logger.warning('Abmelden fehlgeschlagen: $failure');
      return (status: SignOutStatus.failed, failure: failure);
    } finally {
      state = false;
      link.close();
    }
  }

  /// Meldet erneut an und löscht das Konto. Die Serverdaten entfernt der
  /// Auth-Trigger `onUserDeleted`. Liefert `null` bei Erfolg.
  Future<Failure?> deleteAccount(String password) async {
    final uid = ref.read(currentUidProvider);
    if (state || uid == null) return null;
    final link = ref.keepAlive();
    state = true;
    final logger = ref.read(appLoggerProvider);
    final auth = ref.read(authRepositoryProvider);
    try {
      final images = ref.read(imageStoreProvider);
      await auth.reauthenticate(uid: uid, password: password);
      // Vor dem Schließen der Sitzung: Scheitert das Löschen, bleibt der Screen
      // stehen und zeigt den Fehler.
      await auth.deleteAccount(uid);
      final closing = ref.read(sessionClosingProvider.notifier);
      closing.set(closing: true);
      try {
        await Future<void>.delayed(Duration.zero);
        await _clearDevice(images, logger);
        await _waitUntilSignedOut(logger);
      } finally {
        closing.set(closing: false);
      }
      return null;
    } on Failure catch (failure) {
      logger.warning('Account-Löschung fehlgeschlagen: $failure');
      return failure;
    } finally {
      state = false;
      link.close();
    }
  }

  /// Wartet, bis Firestore alles bestätigt hat und kein Bild mehr auf den
  /// Upload wartet. Hört frisch auf den Store, damit kein alter Stand zählt.
  Future<void> _waitForSync(ImageStore images) async {
    final uploaded = Completer<void>();
    final subscription = images.watchPending().listen(
      (pending) {
        if (pending.isEmpty && !uploaded.isCompleted) uploaded.complete();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!uploaded.isCompleted) uploaded.completeError(error, stackTrace);
      },
    );
    try {
      await Future.wait([
        ref.read(firestoreSessionProvider).waitForPendingWrites(),
        uploaded.future,
      ]).timeout(ref.read(signOutSyncTimeoutProvider));
    } finally {
      unawaited(subscription.cancel());
    }
  }

  /// Reste auf dem Gerät blockieren das Abmelden nicht: Die Rules schützen die
  /// Serverdaten, und andere Konten lesen andere Pfade.
  Future<void> _clearDevice(ImageStore images, AppLogger logger) async {
    try {
      await ref.read(firestoreSessionProvider).clearLocalCache();
    } on Failure catch (failure, stackTrace) {
      logger.error('Offline-Cache nicht geleert', failure, stackTrace);
    }
    try {
      await images.clear();
    } on Object catch (error, stackTrace) {
      logger.error('Bilder auf dem Gerät nicht gelöscht', error, stackTrace);
    }
  }

  /// Gibt `currentUidProvider` erst frei, wenn der Auth-Stream die Abmeldung
  /// gemeldet hat, damit keine Listener der alten UID neu starten.
  Future<void> _waitUntilSignedOut(AppLogger logger) async {
    final signedOut = Completer<void>();
    final subscription = ref.listen(authStateProvider, (_, next) {
      if (next.hasValue && next.value == null && !signedOut.isCompleted) {
        signedOut.complete();
      }
    }, fireImmediately: true);
    try {
      await signedOut.future.timeout(const Duration(seconds: 5));
    } on TimeoutException {
      logger.warning('Auth-Stream meldet die Abmeldung nicht');
    } finally {
      subscription.close();
    }
  }
}
