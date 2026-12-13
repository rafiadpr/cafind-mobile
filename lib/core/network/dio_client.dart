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
    debugPrint(
      '🚀 [DioClient] Initializing HTTP client with Base URL: ${ApiEndpoints.baseUrl}',
    );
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
      _AutoFallbackInterceptor(_dio),
      _LoggingInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  /// Maps DioException to a typed [Failure] for clean error propagation.
  static Failure handleDioError(DioException e) {
    final fullUrl = e.requestOptions.uri.toString();
    debugPrint(
      '⚠️ [DioClient.handleDioError] Exception caught for URL: $fullUrl',
    );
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
        final message =
            e.response?.data?['detail'] ?? e.message ?? 'Server error';
        return ServerFailure(message.toString(), statusCode: statusCode);
      default:
        return NetworkFailure(e.message ?? 'Network error occurred');
    }
  }
}

/// Recovers each eligible request once; discovery is shared across callers.
class _AutoFallbackInterceptor extends Interceptor {
  final Dio _dio;
  static const _retried = 'cafind.connectionRetried';

  _AutoFallbackInterceptor(this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!Uri.parse(options.path).hasScheme) {
      options.baseUrl = ApiEndpoints.baseUrl;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final connectionFailed =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;
    // Retry reads and read-only POST APIs, never arbitrary mutations.
    final safeToRetry =
        request.method == 'GET' ||
        request.method == 'HEAD' ||
        (request.method == 'POST' &&
            [
              ApiEndpoints.search,
              ApiEndpoints.recommend,
              ApiEndpoints.cafeNotificationSuggestion,
            ].contains(request.path));
    if (!connectionFailed ||
        !safeToRetry ||
        request.extra[_retried] == true ||
        Uri.parse(request.path).hasScheme ||
        request.cancelToken?.isCancelled == true) {
      return handler.next(err);
    }

    try {
      // Another failed request may already have switched the active backend.
      final target = request.baseUrl != ApiEndpoints.baseUrl
          ? ApiEndpoints.baseUrl
          : await ApiEndpoints.discoverWorkingBaseUrl();
      if (target == null || request.cancelToken?.isCancelled == true) {
        return handler.next(err);
      }
      _dio.options.baseUrl = target;
      final response = await _dio.fetch<dynamic>(
        request.copyWith(
          baseUrl: target,
          extra: {...request.extra, _retried: true},
        ),
      );
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    } catch (_) {
      return handler.next(err);
    }
  }
}

/// Detailed logging interceptor — prints full request URL, response status code, and response body.
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint(
      '🌐 [DIO Request] --> ${options.method.toUpperCase()} ${options.uri}',
    );
    if (options.queryParameters.isNotEmpty) {
      debugPrint('   Query Params: ${options.queryParameters}');
    }
    if (options.data != null && options.path != ApiEndpoints.cafeNotificationSuggestion) {
      debugPrint('   Request Body: ${options.data}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      '✅ [DIO Response] <-- [${response.statusCode}] ${response.requestOptions.uri}',
    );
    debugPrint('   Response Body: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode ?? 'NO_RESPONSE';
    debugPrint('❌ [DIO Error] <-- [$statusCode] ${err.requestOptions.uri}');
    debugPrint('   Error Type: ${err.type}');
    if (err.requestOptions.path == ApiEndpoints.cafeNotificationSuggestion) {
      return handler.next(err);
    }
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
