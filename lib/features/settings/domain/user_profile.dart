import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';

/// Profil des Kontos (`users/{uid}`).
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({required String displayName, String? photoPath}) =
      _UserProfile;

  static const maxNameLength = 60;
}

abstract interface class UserProfileRepository {
  /// `null`, solange kein Name vergeben ist.
  Stream<UserProfile?> watch();

  Future<void> setDisplayName(String name);

  Future<void> setPhoto(String? photoPath);
}
