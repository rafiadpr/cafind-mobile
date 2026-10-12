import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Cafind API Endpoint Constants
///
/// Base URL configuration:
/// - Physical device (via Wi-Fi / Local Area Network):
///   Connects to the host computer's LAN IP: `http://192.168.0.42:8000`.
/// - Android Physical Device (via USB adb reverse):
///   Connects to localhost: `http://127.0.0.1:8000` (zero latency, bypasses router/firewalls).
/// - Android Emulator:
///   Connects via the emulator loopback alias: `http://10.0.2.2:8000`.
/// - Web / Desktop / iOS Simulator:
///   Connects to localhost: `http://127.0.0.1:8000`.
/// - Custom override via CLI flag:
///   `flutter run --dart-define=API_BASE_URL=http://<YOUR_IP>:8000`
class ApiEndpoints {
  ApiEndpoints._();

  /// Optional compile-time environment variable:
  /// `--dart-define=API_BASE_URL=http://192.168.0.42:8000`
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Host machine local LAN IP.
  /// Current active Wi-Fi IP is 192.168.0.42.
  /// If your Wi-Fi changes, update this string or pass `--dart-define=API_BASE_URL=...`.
  static const String hostLanIp = '192.168.0.42';
  static const String defaultPort = '8000';

  /// Android emulator loopback address (maps to 127.0.0.1 on the development machine)
  static const String emulatorBaseUrl = 'http://10.0.2.2:$defaultPort';

  /// Physical device base URL pointing to host machine's local Wi-Fi / LAN IP
  static const String physicalDeviceBaseUrl = 'http://$hostLanIp:$defaultPort';

  /// Localhost base URL for Web, Desktop, and Physical Device with `adb reverse tcp:8000 tcp:8000`
  static const String localhostBaseUrl = 'http://127.0.0.1:$defaultPort';

  /// Candidate URLs to automatically probe in parallel when detecting the active server
  static List<String> get candidateBaseUrls {
    final list = <String>[
      if (_runtimeBaseUrl != null && _runtimeBaseUrl!.isNotEmpty) _runtimeBaseUrl!,
      if (_envBaseUrl.isNotEmpty) _envBaseUrl,
      localhostBaseUrl,                   // http://127.0.0.1:8000 (ADB reverse / direct USB)
      physicalDeviceBaseUrl,              // http://192.168.0.42:8000 (Current Wi-Fi LAN)
      'http://192.168.0.236:$defaultPort',  // Home Wi-Fi alternate IP
      emulatorBaseUrl,                    // http://10.0.2.2:8000 (Android Emulator)
      'http://172.20.10.4:$defaultPort',  // Mobile Hotspot IP
      'http://192.168.18.20:$defaultPort', // LAN Rumah
      'http://192.168.68.143:$defaultPort' // IP Kampus
    ];
    return list.toSet().toList();
  }

  /// Concurrently tests candidate Base URLs via `/health` with a fast timeout.
  /// Sets and returns the first responding candidate Base URL immediately.
  static Future<String?> discoverWorkingBaseUrl({
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    final candidates = candidateBaseUrls;
    debugPrint('🔎 [ApiEndpoints] Probing ${candidates.length} candidates in parallel: $candidates');

    final completer = Completer<String?>();
    var pending = candidates.length;

    for (final candidate in candidates) {
      _probeCandidate(candidate, timeout).then((isHealthy) {
        if (isHealthy && !completer.isCompleted) {
          debugPrint('🎯 [ApiEndpoints] Auto-detected working backend: $candidate');
          setBaseUrl(candidate);
          completer.complete(candidate);
        } else {
          pending--;
          if (pending == 0 && !completer.isCompleted) {
            debugPrint('⚠️ [ApiEndpoints] No candidate responded within ${timeout.inMilliseconds}ms. Retaining: $baseUrl');
            completer.complete(null);
          }
        }
      }).catchError((_) {
        pending--;
        if (pending == 0 && !completer.isCompleted) {
          completer.complete(null);
        }
      });
    }

    return completer.future;
  }

  static Future<bool> _probeCandidate(String candidateUrl, Duration timeout) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: timeout,
          receiveTimeout: timeout,
        ),
      );
      final resp = await dio.get<dynamic>('$candidateUrl/health');
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Runtime override if changed dynamically during an app session
  static String? _runtimeBaseUrl;

  /// Allows dynamically updating the base URL at runtime (e.g. from developer settings)
  static void setBaseUrl(String url) {
    _runtimeBaseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    debugPrint('🔧 [ApiEndpoints] Base URL updated to: $_runtimeBaseUrl');
  }


  /// Active Base URL with priority:
  /// 1. Runtime override (if set)
  /// 2. Compile-time `--dart-define=API_BASE_URL` (if provided)
  /// 3. Web/desktop localhost if kIsWeb
  /// 4. Default: host machine LAN IP for physical device testing
  static String get baseUrl {
    if (_runtimeBaseUrl != null && _runtimeBaseUrl!.isNotEmpty) {
      return _runtimeBaseUrl!;
    }
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kIsWeb) {
      return localhostBaseUrl;
    }
    // Default fallback: physical device LAN IP
    return physicalDeviceBaseUrl;
  }

  // Cafe endpoints
  static const String cafes = '/api/v1/cafes';
  static String cafeDetail(String id) => '/api/v1/cafes/$id';

  // ML-powered endpoints
  static const String search = '/api/v1/search';          // Semantic search (SBERT)
  static const String recommend = '/api/v1/recommend';    // ABSA-based recommendation
  static const String reviews = '/api/v1/reviews';
}
