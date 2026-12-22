import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/error/app_logger.dart';
import '../core/images/cloud_image_store.dart';
import '../core/images/image_compressor.dart';
import '../core/images/image_store.dart';
import '../core/images/remote_images.dart';
import '../core/images/signed_out_image_store.dart';
import '../features/auth/application/auth_providers.dart';

part 'image_sync.g.dart';

/// Umsetzung für `imageStoreProvider`: je Konto ein eigener Store.
ImageStore createImageStore(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return SignedOutImageStore(_imagesDirectory);
  final store = CloudImageStore(
    uid: uid,
    directory: _imagesDirectory,
    compressor: ref.watch(imageCompressorProvider),
    remote: ref.watch(remoteImagesProvider),
    logger: ref.watch(appLoggerProvider),
  );
  ref.onDispose(store.dispose);
  return store;
}

/// Nicht der Cache-Ordner: Den leert das System, auch wenn noch Uploads warten.
Future<Directory> _imagesDirectory() async =>
    Directory(p.join((await getApplicationSupportDirectory()).path, 'images'));

/// Setzt offene Uploads beim Start, beim Kontowechsel und bei der Rückkehr in
/// den Vordergrund fort. Wird von der App einmal beobachtet.
@Riverpod(keepAlive: true)
void imageUploads(Ref ref) {
  final store = ref.watch(imageStoreProvider);
  void resume() => unawaited(store.resume());
  final lifecycle = AppLifecycleListener(onResume: resume);
  ref.onDispose(lifecycle.dispose);
  resume();
}
