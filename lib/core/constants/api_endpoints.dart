import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Development uses ADB reverse (stable localhost), or addresses supplied by
/// scripts/run-mobile.ps1. No developer-specific LAN addresses belong here.
class ApiEndpoints {
  ApiEndpoints._();

  static const _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _envCandidates = String.fromEnvironment('API_CANDIDATE_URLS');
  static const fixedDeploymentOrigin = bool.fromEnvironment('CAFIND_FIXED_API_ORIGIN');
  static const defaultPort = '8000';
  static const localhostBaseUrl = 'http://127.0.0.1:$defaultPort';
  static const emulatorBaseUrl = 'http://10.0.2.2:$defaultPort';
  static String? _runtimeBaseUrl;
  static Future<String?>? _discovery;

  static String get baseUrl =>
      _runtimeBaseUrl ??
      (_envBaseUrl.isNotEmpty ? _envBaseUrl : localhostBaseUrl);

  static List<String> get candidateBaseUrls => <String>{
    ?_runtimeBaseUrl,
    if (_envBaseUrl.isNotEmpty) _envBaseUrl,
    ..._envCandidates.split(',').where((url) => url.trim().isNotEmpty),
    if (_envBaseUrl.isEmpty && _envCandidates.isEmpty) ...[
      localhostBaseUrl,
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        emulatorBaseUrl,
    ],
  }.map((url) => url.trim().replaceFirst(RegExp(r'/+$'), '')).toSet().toList();

  /// All callers await the same discovery, including concurrent failed requests.
  static Future<String?> discoverWorkingBaseUrl({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (fixedDeploymentOrigin) return null;
    if (_discovery != null) return _discovery!;
    final future = _discover(timeout);
    _discovery = future;
    try {
      return await future;
    } finally {
      _discovery = null;
    }
  }

  static Future<String?> _discover(Duration timeout) async {
    final preferred =
        _runtimeBaseUrl ?? (_envBaseUrl.isEmpty ? null : _envBaseUrl);
    if (preferred != null && await _probeCandidate(preferred, timeout)) {
      setBaseUrl(preferred);
      return baseUrl;
    }
    final candidates = candidateBaseUrls.where((url) => url != preferred).toList();
    if (candidates.isEmpty) return null;
    debugPrint(
      '[ApiEndpoints] Probing ${candidates.length} candidates: $candidates',
    );
    final completer = Completer<String?>();
    var pending = candidates.length;
    for (final candidate in candidates) {
      unawaited(
        _probeCandidate(candidate, timeout).then((healthy) {
          if (healthy && !completer.isCompleted) {
            setBaseUrl(candidate);
            completer.complete(candidate);
          }
          if (--pending == 0 && !completer.isCompleted) {
            debugPrint(
              '[ApiEndpoints] Backend unreachable. Run scripts/run-mobile.ps1 '
              'to configure ADB, or use -Connection lan on the same network.',
            );
            completer.complete(null);
          }
        }),
      );
    }
    return completer.future;
  }

  static Future<bool> _probeCandidate(String url, Duration timeout) async {
    if (!_isValidOrigin(url)) return false;
    url = url.trim().replaceFirst(RegExp(r'/+$'), '');
    final dio = Dio(
      BaseOptions(
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
      ),
    );
    try {
      final response = await dio.get<dynamic>('$url/health').timeout(timeout);
      final data = response.data;
      return response.statusCode == 200 &&
          data is Map &&
          data['status'] == 'ok' &&
          data['service'] == 'cafind-api';
    } catch (_) {
      return false;
    } finally {
      dio.close(force: true);
    }
  }

  static bool _isValidOrigin(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        uri.hasAuthority &&
        uri.host.isNotEmpty &&
        ['http', 'https'].contains(uri.scheme) &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/');
  }

  static void setBaseUrl(String url) {
    if (!_isValidOrigin(url)) {
      throw ArgumentError.value(
        url,
        'url',
        'Expected an HTTP(S) server origin',
      );
    }
    _runtimeBaseUrl = url.trim().replaceFirst(RegExp(r'/+$'), '');
    debugPrint('[ApiEndpoints] Active backend: $_runtimeBaseUrl');
  }

  static const cafes = '/api/v1/cafes';
  static const cafeNotificationSuggestion = '$cafes/notification-suggestion';
  static String cafeDetail(String id) => '/api/v1/cafes/$id';
  static const search = '/api/v1/search';
  static const recommend = '/api/v1/recommend';
  static const reviews = '/api/v1/reviews';
}
