import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/error/provider_retry.dart';

void main() {
  Future<AsyncValue<int>> load(Failure failure) async {
    final container = ProviderContainer.test(retry: retryWhenOffline);
    final provider = StreamProvider<int>((_) => Stream.error(failure));
    final subscription = container.listen(provider, (_, _) {});
    await pumpEventQueue();
    return subscription.read();
  }

  test('eine Ablehnung steht sofort als Fehler da', () async {
    final value = await load(const Failure.permission());
    expect(value, isA<AsyncError<int>>());
    expect(value.isLoading, isFalse);
  });

  test('ohne Netz läuft ein neuer Versuch', () async {
    expect((await load(const Failure.network())).retrying, isTrue);
  });
}
