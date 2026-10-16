import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_endpoints.dart';
import '../errors/failures.dart';

/// Dio HTTP client with pre-configured interceptors, timeouts, and error mapping.
/// Provided as a singleton via Riverpod so all datasources share one instance.
class DioClient {
  late final Dio _dio;

  DioClient() {
    debugPrint('🚀 [DioClient] Initializing HTTP client with Base URL: ${ApiEndpoints.baseUrl}');
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        // Increased to 15s to accommodate Wi-Fi/LAN discovery and local network latency
        connectTimeout: const Duration(seconds: 15),
        // ML inference endpoints (ABSA, SBERT) and DB queries can take longer
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _LoggingInterceptor(),
      _AutoFallbackInterceptor(_dio),
    ]);
  }

  Dio get dio => _dio;

  /// Maps DioException to a typed [Failure] for clean error propagation.
  static Failure handleDioError(DioException e) {
    final fullUrl = e.requestOptions.uri.toString();
    debugPrint('⚠️ [DioClient.handleDioError] Exception caught for URL: $fullUrl');
    debugPrint('   Type: ${e.type}');
    debugPrint('   Message: ${e.message}');
    if (e.error != null) {
      debugPrint('   Inner Error: ${e.error}');
    }
    if (e.response != null) {
      debugPrint('   Status: ${e.response?.statusCode}');
      debugPrint('   Body: ${e.response?.data}');
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const ConnectionFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['detail'] ?? e.message ?? 'Server error';
        return ServerFailure(message.toString(), statusCode: statusCode);
      default:
        return NetworkFailure(e.message ?? 'Network error occurred');
    }
  }
}

/// Automatically tests alternative candidate Base URLs (LAN IP, Emulator 10.0.2.2, localhost)
/// if the primary Base URL fails with a connection timeout or network error.
/// Probes the current server first before attempting any candidate fallback.
class _AutoFallbackInterceptor extends Interceptor {
  final Dio _dio;
  bool _isProbingOrSwitching = false;

  _AutoFallbackInterceptor(this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!options.path.startsWith('http')) {
      options.baseUrl = ApiEndpoints.baseUrl;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final isConnectionError = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;

    // Only handle connection errors, and prevent re-entry loops
    if (!isConnectionError || _isProbingOrSwitching) {
      return handler.next(err);
    }

    final fullUrl = err.requestOptions.uri.toString();
    final currentBase = ApiEndpoints.baseUrl;

    // 1. Log the root cause and inner error before probing
    debugPrint('🛑 [DioClient] Primary request failed: ${err.requestOptions.method} $fullUrl');
    debugPrint('   Type: ${err.type}');
    debugPrint('   Message: ${err.message}');
    debugPrint('   Inner Error: ${err.error}');
    if (err.response != null) {
      debugPrint('   Status: ${err.response?.statusCode}');
    }
    debugPrint('   Current Base URL: $currentBase');

    _isProbingOrSwitching = true;

    try {
      // 2. Health check on the CURRENT Base URL first!
      // If currentBase actually responds to /health, the server is NOT down or wrong IP.
      // Do NOT switch to other candidates if currentBase is responsive.
      final isCurrentServerAlive = await _probeHost(currentBase, timeoutSeconds: 3);
      if (isCurrentServerAlive) {
        debugPrint('ℹ️ [DioClient] Current server ($currentBase) is verified ALIVE & reachable.');
        debugPrint('   The error was not an invalid host, but request latency / processing timeout.');
        debugPrint('   Retrying original request once on $currentBase...');

        try {
          final retryResponse = await _replayRequest(err);
          debugPrint('✅ [DioClient] Retry on current server succeeded!');
          return handler.resolve(retryResponse);
        } catch (retryErr) {
          debugPrint('⚠️ [DioClient] Retry on current server also failed: $retryErr');
          return handler.next(err);
        }
      }

      // 3. Current host is truly unreachable — probe fallback candidates in parallel
      debugPrint('🔍 [DioClient] Current host ($currentBase) is unreachable. Probing candidate Base URLs in parallel...');
      final discoveredBase = await ApiEndpoints.discoverWorkingBaseUrl(
        timeout: const Duration(seconds: 2),
      );

      if (discoveredBase != null && discoveredBase != currentBase) {
        debugPrint('✅ [DioClient] Candidate $discoveredBase responded 200 OK! Switching active Base URL.');
        _dio.options.baseUrl = discoveredBase;

        try {
          final response = await _replayRequest(err);
          debugPrint('✅ [DioClient] Successfully recovered request using $discoveredBase!');
          return handler.resolve(response);
        } catch (replayErr) {
          debugPrint('⚠️ [DioClient] Request replay failed on new host $discoveredBase: $replayErr');
        }
      } else {
        debugPrint('❌ [DioClient] All candidate Base URLs unreachable. Retaining original Base URL ($currentBase).');
      }
    } finally {
      _isProbingOrSwitching = false;
    }


    return handler.next(err);
  }

  Future<bool> _probeHost(String baseUrl, {int timeoutSeconds = 3}) async {
    try {
      final probeDio = Dio(
        BaseOptions(
          connectTimeout: Duration(seconds: timeoutSeconds),
          receiveTimeout: Duration(seconds: timeoutSeconds),
        ),
      );
      final resp = await probeDio.get<dynamic>('$baseUrl/health');
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Response<dynamic>> _replayRequest(DioException err) {
    var path = err.requestOptions.path;
    if (path.startsWith('http')) {
      final oldUri = Uri.parse(path);
      path = oldUri.path;
    }

    final newOptions = Options(
      method: err.requestOptions.method,
      headers: err.requestOptions.headers,
      responseType: err.requestOptions.responseType,
      contentType: err.requestOptions.contentType,
      receiveTimeout: err.requestOptions.receiveTimeout,
      sendTimeout: err.requestOptions.sendTimeout,
    );

    return _dio.request<dynamic>(
      path,
      data: err.requestOptions.data,
      queryParameters: err.requestOptions.queryParameters,
      options: newOptions,
    );
  }
}

/// Detailed logging interceptor — prints full request URL, response status code, and response body.
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('🌐 [DIO Request] --> ${options.method.toUpperCase()} ${options.uri}');
    if (options.queryParameters.isNotEmpty) {
      debugPrint('   Query Params: ${options.queryParameters}');
    }
    if (options.data != null) {
      debugPrint('   Request Body: ${options.data}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('✅ [DIO Response] <-- [${response.statusCode}] ${response.requestOptions.uri}');
    debugPrint('   Response Body: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode ?? 'NO_RESPONSE';
    debugPrint('❌ [DIO Error] <-- [$statusCode] ${err.requestOptions.uri}');
    debugPrint('   Error Type: ${err.type}');
    debugPrint('   Error Message: ${err.message}');
    if (err.error != null) {
      debugPrint('   Inner Error: ${err.error}');
    }
    if (err.response?.data != null) {
      debugPrint('   Error Response Body: ${err.response?.data}');
    }
    handler.next(err);
  }
}


// --- Riverpod Provider ---
/// Global provider for the DioClient. Inject this into all remote datasources.
final dioClientProvider = Provider<DioClient>((ref) => DioClient());