import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../error/app_logger.dart';
import '../error/failure.dart';
import '../firebase/firebase_providers.dart';
import '../firebase/firestore_converter.dart';
import '../firebase/firestore_operation.dart';
import 'app_version.dart';

part 'update_required.g.dart';

/// Version dieser Installation; `null`, wenn sie sich nicht lesen lässt.
@Riverpod(keepAlive: true)
Future<AppVersion?> installedVersion(Ref ref) async =>
    AppVersion.tryParse((await PackageInfo.fromPlatform()).version);

/// `true`, wenn `config/app` eine neuere Version verlangt. Einmal je Start und
/// nur mit Antwort vom Server: Ohne Netz oder bei Fehlern bleibt es bei
/// `false`, die App sperrt sich nie auf Verdacht.
@Riverpod(keepAlive: true)
Future<bool> updateRequired(Ref ref) async {
  // Vor dem ersten await lesen, danach kann der Provider entsorgt sein.
  final logger = ref.read(appLoggerProvider);
  try {
    final firestore = ref.read(firestoreProvider);
    final installed = await ref.watch(installedVersionProvider.future);
    final config = await firestoreCommand(
      () => firestore
          .doc(FirestorePaths.appConfig)
          .get(const GetOptions(source: Source.server)),
    );
    return isUpdateRequired(
      config: config.data(),
      installed: installed,
      platform: defaultTargetPlatform,
    );
  } on NetworkFailure {
    logger.info('Mindestversion ohne Netz nicht geprüft');
    return false;
  } on Object catch (error, stack) {
    logger.warning('Mindestversion nicht geprüft', error, stack);
    return false;
  }
}

/// Fehlende oder unlesbare Angaben verlangen nie ein Update.
bool isUpdateRequired({
  required Map<String, dynamic>? config,
  required AppVersion? installed,
  required TargetPlatform platform,
}) {
  final field = switch (platform) {
    TargetPlatform.iOS => 'minVersionIos',
    TargetPlatform.android => 'minVersionAndroid',
    _ => null,
  };
  final minimum = switch (config?[field]) {
    final String text => AppVersion.tryParse(text),
    _ => null,
  };
  return minimum != null && installed != null && installed < minimum;
}
