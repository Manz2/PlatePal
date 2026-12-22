import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import 'user_profile_providers.dart';

part 'name_submission.g.dart';

typedef NameSubmissionState = ({String name, Failure? failure});

/// Speichert den Namen beim ersten Login, ohne auf den Server zu warten.
/// Bleibt bestehen, weil die Seite schon mit dem lokalen Stand weitergeht:
/// Lehnt der Server ab, stehen Eingabe und Fehler wieder da.
@Riverpod(keepAlive: true)
class NameSubmission extends _$NameSubmission {
  @override
  NameSubmissionState? build() {
    ref.watch(currentUidProvider);
    return null;
  }

  void submit(String name) {
    // Nach einem Kontowechsel gilt `mounted` nur für diese `ref` nicht mehr.
    final ref = this.ref;
    final repository = ref.read(userProfileRepositoryProvider);
    if (repository == null) return;
    state = (name: name, failure: null);
    unawaited(
      repository
          .setDisplayName(name)
          .then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) {
              if (error is! Failure) {
                ref
                    .read(appLoggerProvider)
                    .error('Name nicht gespeichert', error, stackTrace);
              }
              if (!ref.mounted || state?.name != name) return;
              state = (
                name: name,
                failure: error is Failure
                    ? error
                    : Failure.unexpected(error, stackTrace),
              );
            },
          ),
    );
  }
}
