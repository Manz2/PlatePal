import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/firestore_user_profile_repository.dart';
import '../domain/user_profile.dart';

part 'user_profile_providers.g.dart';

/// `null` ohne angemeldetes Konto.
@Riverpod(keepAlive: true)
UserProfileRepository? userProfileRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return FirestoreUserProfileRepository(ref.watch(firestoreProvider), uid);
}

/// Profil des angemeldeten Kontos; `null`, solange kein Name vergeben ist.
@Riverpod(keepAlive: true)
Stream<UserProfile?> userProfile(Ref ref) {
  if (ref.watch(currentUidProvider) == null) return Stream.value(null);
  return ref.watch(userProfileRepositoryProvider)!.watch();
}
