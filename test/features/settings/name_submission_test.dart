import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/settings/application/name_submission.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeUserProfileRepository repository;

  ProviderContainer container() => ProviderContainer.test(
    overrides: [
      currentUidProvider.overrideWithValue('uid'),
      userProfileRepositoryProvider.overrideWithValue(repository),
    ],
  );

  setUp(() => repository = FakeUserProfileRepository());

  test('wartet nicht auf den Server', () async {
    repository.serverAck = Completer<void>().future;
    final c = container();
    c.read(nameSubmissionProvider.notifier).submit('Erik');
    await pumpEventQueue();

    expect(repository.profile.value?.displayName, 'Erik');
    expect(c.read(nameSubmissionProvider), (name: 'Erik', failure: null));
  });

  test('merkt sich Eingabe und Fehler', () async {
    repository.writeError = const Failure.permission();
    final c = container();
    c.read(nameSubmissionProvider.notifier).submit('Erik');
    await pumpEventQueue();

    expect(c.read(nameSubmissionProvider), (
      name: 'Erik',
      failure: const Failure.permission(),
    ));
  });
}
