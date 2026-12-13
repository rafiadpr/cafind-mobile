import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/api_endpoints.dart';
import 'core/firebase_options.dart';
import 'core/router/app_router.dart';
import 'core/constants/app_theme.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/cafe_notifications_provider.dart';

/// Entry point.
///
/// Firebase.initializeApp() is wrapped in try-catch so a failed init
/// never produces a black screen — the app will still launch and show
/// an error state instead of silently hanging.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e, st) {
    // Log the error but do NOT rethrow — always reach runApp().
    debugPrint('⚠️  Firebase.initializeApp() failed: $e\n$st');
  }

  // Pre-probe candidate Base URLs in parallel to automatically lock onto
  // the active backend (e.g. adb reverse 127.0.0.1, LAN IP, or emulator)
  try {
    await ApiEndpoints.discoverWorkingBaseUrl();
  } catch (e) {
    debugPrint('⚠️  ApiEndpoints.discoverWorkingBaseUrl() failed: $e');
  }

  runApp(
    ProviderScope(
      observers: [CafindProviderObserver()],
      child: const CafindApp(),
    ),
  );
}
/// Riverpod observer to ensure all provider errors are visibly printed to the console
base class CafindProviderObserver extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('🛑 [Riverpod Failure] Provider "${context.provider}" failed: $error');
    debugPrint('   StackTrace: $stackTrace');
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (newValue is AsyncError) {
      debugPrint('⚠️ [Riverpod AsyncError] Provider "${context.provider}" entered error state:');
      debugPrint('   Error: ${newValue.error}');
      debugPrint('   StackTrace: ${newValue.stackTrace}');
    }
  }
}

class CafindApp extends ConsumerStatefulWidget {
  const CafindApp({super.key});

  @override
  ConsumerState<CafindApp> createState() => _CafindAppState();
}

class _CafindAppState extends ConsumerState<CafindApp> {
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (!CafeNotifications.isSupported) return;
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refreshNotifications()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_refreshNotifications(connect: true));
    });
  }

  Future<void> _refreshNotifications({bool connect = false}) async {
    try {
      final notifications = ref.read(cafeNotificationsProvider.notifier);
      if (connect) {
        await notifications.connect((id) {
          if (mounted) unawaited(ref.read(appRouterProvider).push<void>(AppRoutes.cafeDetailPath(id)));
        });
      }
      if (mounted) await notifications.refresh();
    } catch (error) {
      debugPrint('Cafe notification refresh failed (${error.runtimeType})');
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Cafind',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
