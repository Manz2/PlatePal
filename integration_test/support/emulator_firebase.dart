import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
// Nicht öffentlich exportiert, siehe connectFirestore.
// ignore: implementation_imports
import 'package:cloud_firestore_platform_interface/src/method_channel/method_channel_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:platepal/core/firebase/firebase_providers.dart';

/// Firebase aus der Emulator Suite, als eigene App mit Demo-Werten. So braucht
/// der Test weder `google-services.json` noch `bootstrap.dart`, und weil es
/// keine Standard-App gibt, starten Crashlytics und App Check gar nicht erst.
class EmulatorFirebase {
  EmulatorFirebase._(this.auth, this.firestore, this.storage);

  static const project = 'demo-platepal';
  static const _authPort = 9099;
  static const _firestorePort = 8080;
  static const _storagePort = 9199;

  /// Aus Sicht des Android-Emulators ist das der Rechner, auf dem er läuft.
  static final host = defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1';

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  static Future<EmulatorFirebase> connect() async {
    await _expectRunning('Auth', _authPort);
    await _expectRunning('Firestore', _firestorePort);
    await _expectRunning('Storage', _storagePort);
    final app = await Firebase.initializeApp(
      name: 'integration',
      // Platzhalter; das SDK prüft nur das Format.
      options: FirebaseOptions(
        apiKey: 'A${'0' * 38}',
        appId:
            '1:1234567890:${defaultTargetPlatform.name.toLowerCase()}'
            ':0123456789abcdef',
        messagingSenderId: '1234567890',
        projectId: project,
        storageBucket: '$project.appspot.com',
      ),
    );
    final auth = FirebaseAuth.instanceFor(app: app);
    await auth.useAuthEmulator(host, _authPort);
    final storage = FirebaseStorage.instanceFor(app: app);
    await storage.useStorageEmulator(host, _storagePort);
    return EmulatorFirebase._(auth, connectFirestore(app), storage);
  }

  /// Abmelden beendet die Instanz; `firestoreProvider` baut sie danach neu auf
  /// und braucht den Emulator dabei wieder.
  static FirebaseFirestore connectFirestore(FirebaseApp app) {
    // Das Plugin baut jede Instanz aus der Standard-App, die es hier nicht gibt.
    FirebaseFirestorePlatform.instance = MethodChannelFirebaseFirestore(
      app: app,
      databaseId: '(default)',
    );
    return FirebaseFirestore.instanceFor(app: app)
      ..settings = Settings(
        host: '$host:$_firestorePort',
        sslEnabled: false,
        persistenceEnabled: true,
        cacheSizeBytes: firestoreCacheSizeBytes,
      );
  }

  /// Ohne diese Prüfung sähe ein fehlender Emulator wie ein Fehler der App aus.
  static Future<void> _expectRunning(String name, int port) async {
    try {
      final socket = await Socket.connect(
        host,
        port,
        timeout: const Duration(seconds: 10),
      );
      socket.destroy();
    } on SocketException catch (error) {
      throw StateError('$name-Emulator auf $host:$port fehlt: $error');
    }
  }

  /// Öffnet den Link aus der Bestätigungsmail, die der Auth-Emulator nicht
  /// verschickt, sondern bereithält.
  Future<void> confirmEmail(String email) async {
    final answer = await _get(
      Uri.http('$host:$_authPort', '/emulator/v1/projects/$project/oobCodes'),
    );
    final codes = (jsonDecode(answer) as Map<String, dynamic>)['oobCodes'];
    final mails = [
      for (final code in codes as List<dynamic>)
        if (code
            case {
              'email': final String to,
              'requestType': 'VERIFY_EMAIL',
              'oobLink': final String link,
            }
            when to == email)
          Uri.parse(link),
    ];
    if (mails.isEmpty) {
      throw StateError('Keine Bestätigungsmail an $email: $answer');
    }
    // Der Link nennt die Adresse des Rechners, nicht die aus dem Handy.
    await _get(mails.last.replace(host: host, port: _authPort));
  }

  Future<String> _get(Uri uri) async {
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(uri)).close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw StateError('$uri: ${response.statusCode} $body');
      }
      return body;
    } finally {
      client.close();
    }
  }
}
