import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';

part 'firebase_providers.g.dart';

/// Größe des Firestore-Offline-Caches. `cloud_firestore` erlaubt höchstens
/// 100 MB (oder unbegrenzt).
const firestoreCacheSizeBytes = 100 * 1024 * 1024;

@Riverpod(keepAlive: true)
FirebaseAuth firebaseAuth(Ref ref) => FirebaseAuth.instance;

/// Firestore mit Offline-Persistenz. Die Settings müssen vor dem ersten
/// Zugriff gesetzt werden; deshalb nur über diesen Provider zugreifen.
@Riverpod(keepAlive: true)
FirebaseFirestore firestore(Ref ref) {
  final firestore = FirebaseFirestore.instance;
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: firestoreCacheSizeBytes,
  );
  return firestore;
}

/// Ohne Netz gibt Storage schnell auf statt erst nach zehn Minuten; die
/// Warteschlange der Bilder versucht es später erneut.
@Riverpod(keepAlive: true)
FirebaseStorage firebaseStorage(Ref ref) => FirebaseStorage.instance
  ..setMaxUploadRetryTime(const Duration(minutes: 1))
  ..setMaxDownloadRetryTime(const Duration(seconds: 20))
  ..setMaxOperationRetryTime(const Duration(seconds: 20));

@Riverpod(keepAlive: true)
FirebaseFunctions firebaseFunctions(Ref ref) =>
    FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion);
