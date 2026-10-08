// File generated from google-services.json (project: cafind-5112e)
// Manually populated since FlutterFire CLI was not run.
// If you run `flutterfire configure` later, it will replace this file.
// ignore_for_file: type=lint
library;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  // ── Android (com.cafind.cafind) ────────────────────────────────────────────
  // Values sourced from: android/app/google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDWhILxv7AY9s6TUSecvWmaML0HKsi_OhM',
    appId: '1:555128683022:android:66a021e1a873f391fc5a5f',
    messagingSenderId: '555128683022',
    projectId: 'cafind-5112e',
    storageBucket: 'cafind-5112e.firebasestorage.app',
  );

  // ── Web ────────────────────────────────────────────────────────────────────
  // TODO: Add a Web app in Firebase Console if you need web support,
  // then replace these values.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDWhILxv7AY9s6TUSecvWmaML0HKsi_OhM',
    appId: '1:555128683022:web:TODO',
    messagingSenderId: '555128683022',
    projectId: 'cafind-5112e',
    authDomain: 'cafind-5112e.firebaseapp.com',
    storageBucket: 'cafind-5112e.firebasestorage.app',
  );

  // ── iOS ────────────────────────────────────────────────────────────────────
  // TODO: Download GoogleService-Info.plist from Firebase Console,
  // place it at ios/Runner/GoogleService-Info.plist, then fill these values.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TODO-ios-api-key',
    appId: 'TODO-ios-app-id',
    messagingSenderId: '555128683022',
    projectId: 'cafind-5112e',
    storageBucket: 'cafind-5112e.firebasestorage.app',
    iosBundleId: 'com.cafind.cafind',
  );

  // ── macOS ──────────────────────────────────────────────────────────────────
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'TODO-macos-api-key',
    appId: 'TODO-macos-app-id',
    messagingSenderId: '555128683022',
    projectId: 'cafind-5112e',
    storageBucket: 'cafind-5112e.firebasestorage.app',
    iosBundleId: 'com.cafind.cafind',
  );
}
