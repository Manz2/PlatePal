import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/confirmed_by_server.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/user_profile.dart';

final class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository(FirebaseFirestore firestore, String uid)
    : _user = firestore.doc(FirestorePaths.user(uid));

  final DocumentReference<Map<String, dynamic>> _user;

  @override
  Stream<UserProfile?> watch() => firestoreStream(
    () => confirmedByServer(
      // Ohne Metadaten bliebe die Antwort „gibt es nicht“ des Servers aus,
      // wenn der Cache das schon gesagt hat.
      _user
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => (
              value: _read(snapshot.data()),
              isEmpty: _read(snapshot.data()) == null,
              isFromCache: snapshot.metadata.isFromCache,
            ),
          ),
    ).distinct(),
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
