import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/image_sync.dart';
import 'core/config/app_config.dart';
import 'core/error/provider_retry.dart';
import 'core/images/image_store.dart';
import 'core/settings/device_settings.dart';

/// Startet die App: Firebase, Crashlytics, App Check, Geräte-Einstellungen,
/// `ProviderScope`.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Vor Android 15 nötig, damit der Inhalt hinter die Navigationsleiste reicht.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Gabarito',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  await _initFirebase();
  await _initCrashlytics();
  await _activateAppCheck();
  final prefs = await createSharedPreferences();

  runApp(
    ProviderScope(
      retry: retryWhenOffline,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imageStoreProvider.overrideWith(createImageStore),
      ],
      child: const App(),
    ),
  );
}

/// Die Projektdaten kommen aus `GoogleService-Info.plist` (iOS) und
/// `google-services.json` (Android).
Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp();
  } on FirebaseException catch (error) {
    // Nach einem Hot Restart existiert die native Default-App bereits.
    if (error.code != 'duplicate-app') rethrow;
  }
}

/// In Debug-Builds aus, damit Entwicklungsfehler die Prod-Auswertung nicht
/// verfälschen (docs/architecture/07-error-handling-and-observability.md).
Future<void> _initCrashlytics() async {
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  if (kDebugMode) return;

  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
}

/// Debug-Builds nutzen den Debug-Provider; dessen Token muss in der
/// Firebase-Konsole registriert sein. Release: Play Integrity und App Attest.
Future<void> _activateAppCheck() {
  const debugToken = AppConfig.appCheckDebugToken;
  final token = debugToken.isEmpty ? null : debugToken;
  return FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? AndroidDebugProvider(debugToken: token)
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? AppleDebugProvider(debugToken: token)
        : const AppleAppAttestProvider(),
  );
}
