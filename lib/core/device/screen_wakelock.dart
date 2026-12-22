import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../error/app_logger.dart';

part 'screen_wakelock.g.dart';

/// Schaltet das automatische Abdunkeln des Bildschirms ab und wieder an.
typedef SetScreenWakelock = Future<void> Function({required bool enabled});

@Riverpod(keepAlive: true)
SetScreenWakelock setScreenWakelock(Ref ref) =>
    ({required enabled}) => WakelockPlus.toggle(enable: enabled);

/// Hält den Bildschirm an, solange jemand zuhört.
@riverpod
void keepScreenOn(Ref ref) {
  final setWakelock = ref.watch(setScreenWakelockProvider);
  final logger = ref.watch(appLoggerProvider);

  Future<void> set({required bool enabled}) async {
    try {
      await setWakelock(enabled: enabled);
    } on PlatformException catch (error, stackTrace) {
      // Kochen geht auch, wenn der Bildschirm ausgeht.
      logger.warning('Bildschirm bleibt nicht an', error, stackTrace);
    } on MissingPluginException catch (error, stackTrace) {
      logger.warning('Bildschirm bleibt nicht an', error, stackTrace);
    }
  }

  unawaited(set(enabled: true));
  ref.onDispose(() => unawaited(set(enabled: false)));
}
