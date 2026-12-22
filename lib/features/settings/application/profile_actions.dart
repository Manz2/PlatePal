import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/images/image_picking.dart';
import '../../../core/images/image_store.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/user_profile.dart';
import 'user_profile_providers.dart';

part 'profile_actions.g.dart';

enum PhotoSource { camera, gallery }

/// Was beim Ändern des Profils schiefging.
enum ProfileProblem { photo, save }

typedef ProfileActionsState = ({bool addingPhoto, ProfileProblem? problem});

/// Name und Bild ändern. Wie bei den Rezepten wartet die UI nicht auf den
/// Server; lehnt er später ab, trägt der Zustand den Fehler.
@Riverpod(keepAlive: true)
class ProfileActions extends _$ProfileActions {
  @override
  ProfileActionsState build() {
    // Ein anderes Konto erbt keinen Fehler.
    ref.watch(currentUidProvider);
    return (addingPhoto: false, problem: null);
  }

  void rename(String name) => _write((it) => it.setDisplayName(name.trim()));

  void removePhoto() => _write((it) => it.setPhoto(null));

  Future<void> changePhoto(PhotoSource source) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || state.addingPhoto) return;
    final picking = ref.read(imagePickingProvider);
    final images = ref.read(imageStoreProvider);
    final logger = ref.read(appLoggerProvider);
    state = (addingPhoto: true, problem: null);
    try {
      final path = switch (source) {
        PhotoSource.camera => await picking.takePhoto(),
        PhotoSource.gallery => await picking.pickImage(),
      };
      if (path != null && _isStill(uid)) {
        final image = await images.add(localPath: path, folder: 'profile');
        if (_isStill(uid)) _write((it) => it.setPhoto(image.path));
      }
      if (_isStill(uid)) state = (addingPhoto: false, problem: state.problem);
    } on Object catch (error, stackTrace) {
      logger.warning('Profilbild nicht übernommen', error, stackTrace);
      if (_isStill(uid)) {
        state = (addingPhoto: false, problem: ProfileProblem.photo);
      }
    }
  }

  bool _isStill(String uid) =>
      ref.mounted && ref.read(currentUidProvider) == uid;

  void _write(Future<void> Function(UserProfileRepository repository) write) {
    final repository = ref.read(userProfileRepositoryProvider);
    if (repository == null) return;
    state = (addingPhoto: state.addingPhoto, problem: null);
    unawaited(_track(write(repository)));
  }

  Future<void> _track(Future<void> confirmed) async {
    // Nach einem Kontowechsel gilt `mounted` nur für diese `ref` nicht mehr.
    final ref = this.ref;
    final logger = ref.read(appLoggerProvider);
    try {
      await confirmed;
    } on Failure catch (failure, stackTrace) {
      logger.error('Profil nicht gespeichert', failure, stackTrace);
      if (ref.mounted) {
        state = (addingPhoto: state.addingPhoto, problem: ProfileProblem.save);
      }
    }
  }
}
