import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/settings/application/account_actions.dart';

import '../../../helpers/fakes.dart';
import '../fakes.dart';

class _Auth extends FakeAuthRepository {
  _Auth(this.log) : super(const AuthUser(uid: 'a', emailVerified: true));

  final List<String> log;
  Failure? signOutError;
  Failure? reauthError;
  Failure? deleteError;

  @override
  Future<void> reauthenticate({
    required String uid,
    required String password,
  }) async {
    if (reauthError case final error?) throw error;
    log.add('reauthenticate $uid');
  }

  @override
  Future<void> signOut() async {
    if (signOutError case final error?) throw error;
    log.add('signOut');
    user.value = null;
  }

  @override
  Future<void> deleteAccount(String uid) async {
    if (deleteError case final error?) throw error;
    log.add('delete');
    user.value = null;
  }
}

class _Images extends FakeImageStore {
  _Images(this.log);

  final List<String> log;

  @override
  Future<void> clear() async => log.add('clearImages');
}

void main() {
  late List<String> log;
  late _Auth auth;
  late _Images images;
  late FakeFirestoreSession session;
  late ProviderContainer container;
  String? uidWhileClearing;
  var accountImages = <_Images>[];

  setUp(() async {
    log = [];
    auth = _Auth(log);
    session = FakeFirestoreSession(log);
    accountImages = [];
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        firestoreSessionProvider.overrideWithValue(session),
        // Wie in der App: eine Instanz je Konto.
        imageStoreProvider.overrideWith((ref) {
          ref.watch(currentUidProvider);
          final store = _Images(log);
          accountImages.add(store);
          return store;
        }),
        signOutSyncTimeoutProvider.overrideWithValue(
          const Duration(milliseconds: 20),
        ),
      ],
    );
    uidWhileClearing = 'not cleared';
    session.onClear = () =>
        uidWhileClearing = container.read(currentUidProvider);
    container
      ..listen(currentUidProvider, (_, _) {})
      ..listen(imageStoreProvider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(currentUidProvider), 'a');
    images = container.read(imageStoreProvider) as _Images;
  });

  tearDown(() => container.dispose());

  AccountActions actions() => container.read(accountActionsProvider.notifier);

  test('sign-out closes listeners, clears cache and images and then signs '
      'out', () async {
    final result = await actions().signOut();

    expect(result.status, SignOutStatus.signedOut);
    expect(uidWhileClearing, isNull);
    expect(log, ['clear', 'clearImages', 'signOut']);
    expect(container.read(currentUidProvider), isNull);
    expect(container.read(sessionClosingProvider), isFalse);
  });

  test('keeps the session when the server does not confirm in time', () async {
    session.pending = Completer<void>().future;

    final result = await actions().signOut();

    expect(result.status, SignOutStatus.unsynced);
    expect(log, isEmpty);
    expect(container.read(currentUidProvider), 'a');

    final forced = await actions().signOut(force: true);
    expect(forced.status, SignOutStatus.signedOut);
    expect(log, ['clear', 'clearImages', 'signOut']);
  });

  test('keeps the session while images still wait for upload', () async {
    images.pending.value = {'users/a/profile/1.jpg'};

    final result = await actions().signOut();

    expect(result.status, SignOutStatus.unsynced);
    expect(log, isEmpty);
  });

  test('waits for the image queue to drain', () async {
    images.pending.value = {'users/a/profile/1.jpg'};

    final result = actions().signOut();
    await pumpEventQueue();
    expect(log, isEmpty);
    images.pending.value = {};

    expect((await result).status, SignOutStatus.signedOut);
    expect(log, ['clear', 'clearImages', 'signOut']);
  });

  test('clears the image store of the account that signs out', () async {
    await actions().signOut();
    await pumpEventQueue();

    // Nach dem Abmelden gibt es schon eine neue Instanz; geleert wurde die
    // alte, und zwar genau einmal.
    expect(accountImages.length, greaterThan(1));
    expect(log.where((entry) => entry == 'clearImages'), hasLength(1));
  });

  test('a failed sign-out reopens the session', () async {
    auth.signOutError = const Failure.network();

    final result = await actions().signOut();

    expect(result.status, SignOutStatus.failed);
    expect(result.failure, const Failure.network());
    expect(container.read(currentUidProvider), 'a');
  });

  test('account deletion re-authenticates before deleting', () async {
    final failure = await actions().deleteAccount('secret');

    expect(failure, isNull);
    expect(log, ['reauthenticate a', 'delete', 'clear', 'clearImages']);
    expect(uidWhileClearing, isNull);
    expect(container.read(currentUidProvider), isNull);
  });

  test('a failed deletion never closes the session', () async {
    auth.deleteError = const Failure.network();
    final uids = <String?>[];
    container.listen(currentUidProvider, (_, uid) => uids.add(uid));

    final failure = await actions().deleteAccount('secret');
    await pumpEventQueue();

    expect(failure, const Failure.network());
    expect(log, ['reauthenticate a']);
    expect(uids, isEmpty);
  });

  test('a wrong password deletes nothing', () async {
    auth.reauthError = const Failure.auth('wrong-password');

    final failure = await actions().deleteAccount('wrong');

    expect(failure, const Failure.auth('wrong-password'));
    expect(log, isEmpty);
    expect(container.read(currentUidProvider), 'a');
  });
}
