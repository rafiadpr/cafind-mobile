import 'package:cafind/core/constants/api_endpoints.dart';
import 'package:cafind/main.dart' show CafindApp;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (ApiEndpoints.baseUrl != 'http://127.0.0.1:18092') {
    throw StateError('The Appium build requires the loopback PMPL fixture.');
  }
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'fake-api-key',
      appId: '1:1234567890:android:1234567890abcd',
      messagingSenderId: '1234567890',
      projectId: 'demo-cafind-appium',
    ),
  );
  await FirebaseAuth.instance.useAuthEmulator(
    '127.0.0.1',
    19119,
    automaticHostMapping: false,
  );
  runApp(const ProviderScope(child: CafindApp()));
}
