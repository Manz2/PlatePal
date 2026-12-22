import 'package:platepal/core/firebase/firestore_session.dart';
import 'package:platepal/core/images/image_picking.dart';

/// [pending] steuert die Bestätigung des Servers.
class FakeFirestoreSession implements FirestoreSession {
  FakeFirestoreSession([List<String>? log]) : log = log ?? [];

  final List<String> log;

  /// Ohne Wert bestätigt er sofort. Kein fertiges Future als Vorgabe: Es
  /// gehörte zur Zone von `setUp` und würde im Widget-Test nie fertig.
  Future<void>? pending;
  void Function()? onClear;

  @override
  Future<void> waitForPendingWrites() => pending ?? Future.value();

  @override
  Future<void> clearLocalCache() async {
    onClear?.call();
    log.add('clear');
  }
}

class FakeImagePicking implements ImagePicking {
  String? path = 'bowl.jpg';
  Error? error;
  final calls = <String>[];

  @override
  Future<String?> takePhoto() async {
    calls.add('camera');
    if (error case final error?) throw error;
    return path;
  }

  @override
  Future<List<String>> pickFromGallery({int limit = 1}) async {
    calls.add('gallery');
    if (error case final error?) throw error;
    return [?path];
  }
}
