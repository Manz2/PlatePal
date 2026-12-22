import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failure.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/user_profile.dart';

final class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository(FirebaseFirestore firestore, String uid)
    : _user = firestore.doc(FirestorePaths.user(uid));

  /// Wartezeit auf den Server, wenn das Gerät kein Profil kennt.
  static const serverTimeout = Duration(seconds: 8);

  final DocumentReference<Map<String, dynamic>> _user;

  @override
  Stream<UserProfile?> watch() => firestoreStream(
    () => confirmedProfiles(
      // Ohne Metadaten bliebe die Antwort „gibt es nicht“ des Servers aus,
      // wenn der Cache das schon gesagt hat.
      _user
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => (
              profile: _read(snapshot.data()),
              isFromCache: snapshot.metadata.isFromCache,
            ),
          ),
      timeout: serverTimeout,
    ),
  );

  @override
  Future<void> setDisplayName(String name) => firestoreCommand(
    () => _user.set({
      'displayName': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)),
  );

  @override
  Future<void> setPhoto(String? photoPath) => firestoreCommand(
    () => _user.update({
      'photoPath': photoPath,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );
}

UserProfile? _read(Map<String, dynamic>? data) {
  final name = data?['displayName'];
  if (name is! String || name.isEmpty) return null;
  final photoPath = data?['photoPath'];
  return UserProfile(
    displayName: name,
    photoPath: photoPath is String ? photoPath : null,
  );
}

/// Ein fehlendes Profil zählt erst, wenn der Server es bestätigt: Auf einem
/// neuen Gerät ohne Netz ist nur der Cache leer. Kommt innerhalb von [timeout]
/// nichts Brauchbares, meldet der Stream einmal [Failure.network] und läuft
/// weiter.
Stream<UserProfile?> confirmedProfiles(
  Stream<({UserProfile? profile, bool isFromCache})> snapshots, {
  required Duration timeout,
}) {
  late final StreamSubscription<void> subscription;
  late final Timer timer;
  late final StreamController<UserProfile?> controller;
  controller = StreamController(
    onListen: () {
      timer = Timer(
        timeout,
        () => controller.addError(const Failure.network(), StackTrace.current),
      );
      subscription = snapshots.listen(
        (snapshot) {
          if (snapshot.profile == null && snapshot.isFromCache) return;
          timer.cancel();
          controller.add(snapshot.profile);
        },
        onError: (Object error, StackTrace stack) {
          timer.cancel();
          controller.addError(error, stack);
        },
        onDone: () {
          timer.cancel();
          unawaited(controller.close());
        },
      );
    },
    onCancel: () {
      timer.cancel();
      return subscription.cancel();
    },
  );
  return controller.stream.distinct();
}
