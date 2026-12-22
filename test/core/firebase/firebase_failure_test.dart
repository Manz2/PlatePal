import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/firebase_failure.dart';

void main() {
  Failure map(String code) =>
      failureFromFirebase(FirebaseException(plugin: 'x', code: code));

  test('Codes aus Firestore und Storage', () {
    for (final code in ['permission-denied', 'unauthorized']) {
      expect(map(code), const Failure.permission());
    }
    for (final code in ['not-found', 'object-not-found']) {
      expect(map(code), const Failure.notFound());
    }
    for (final code in ['unavailable', 'retry-limit-exceeded', 'canceled']) {
      expect(map(code), const Failure.network());
    }
    expect(map('quota-exceeded'), isA<UnexpectedFailure>());
  });
}
