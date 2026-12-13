import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cafind/core/constants/api_endpoints.dart';
import 'package:cafind/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final Future<ResponseBody> Function(RequestOptions) respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? body,
    Future<void>? cancelFuture,
  ) => respond(options);
  @override
  void close({bool force = false}) {}
}

void main() {
  late HttpServer healthServer;
  late String origin;
  var healthRequests = 0;
  var validIdentity = true;

  setUp(() async {
    healthRequests = 0;
    validIdentity = true;
    healthServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    origin = 'http://127.0.0.1:${healthServer.port}';
    ApiEndpoints.setBaseUrl(origin);
    healthServer.listen((request) async {
      healthRequests++;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'status': 'ok',
          'service': validIdentity ? 'cafind-api' : 'unrelated-api',
        }),
      );
      await request.response.close();
    });
  });
  tearDown(() async => healthServer.close(force: true));

  test('concurrent discovery shares one health probe', () async {
    final results = await Future.wait(
      List.generate(5, (_) => ApiEndpoints.discoverWorkingBaseUrl()),
    );
    expect(results, everyElement(origin));
    expect(healthRequests, 1);
  });

  test('HTTP 200 from another service is not accepted', () async {
    validIdentity = false;
    final result = await ApiEndpoints.discoverWorkingBaseUrl(
      timeout: const Duration(milliseconds: 200),
    );
    expect(result, isNot(origin));
  });

  test('concurrent failures all recover and retain request options', () async {
    final client = DioClient().dio;
    addTearDown(() => client.close(force: true));
    final attempts = <String, int>{};
    client.httpClientAdapter = _Adapter((request) async {
      final count = attempts.update(
        request.path,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
      if (count == 1) {
        throw DioException(
          requestOptions: request,
          type: DioExceptionType.connectionError,
        );
      }
      expect(request.baseUrl, origin);
      expect(request.headers['X-Test'], 'preserved');
      expect(request.queryParameters['page'], 2);
      return ResponseBody.fromString(
        '{"data":[]}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });
    final results = await Future.wait([
      for (final path in ['/api/v1/cafes', '/api/v1/reviews'])
        client.get<dynamic>(
          path,
          queryParameters: {'page': 2},
          options: Options(headers: {'X-Test': 'preserved'}),
        ),
    ]);
    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(attempts.values, everyElement(2));
    expect(healthRequests, 1);
  });

  test('retries stop after one attempt even if health is reachable', () async {
    final client = DioClient().dio;
    addTearDown(() => client.close(force: true));
    var attempts = 0;
    client.httpClientAdapter = _Adapter((request) async {
      attempts++;
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.connectionError,
      );
    });
    await expectLater(
      client.get<dynamic>('/api/v1/cafes'),
      throwsA(isA<DioException>()),
    );
    expect(attempts, 2);
  });

  test('failed requests switch to an already recovered backend', () async {
    final client = DioClient().dio;
    addTearDown(() => client.close(force: true));
    final failedBase = 'http://127.0.0.1:1';
    ApiEndpoints.setBaseUrl(failedBase);
    var attempts = 0;
    client.httpClientAdapter = _Adapter((request) async {
      attempts++;
      if (attempts == 1) {
        expect(request.baseUrl, failedBase);
        ApiEndpoints.setBaseUrl(origin);
        throw DioException(
          requestOptions: request,
          type: DioExceptionType.connectionError,
        );
      }
      expect(request.baseUrl, origin);
      return ResponseBody.fromString('{}', 200);
    });
    expect((await client.get<dynamic>('/api/v1/cafes')).statusCode, 200);
    expect(attempts, 2);
    expect(healthRequests, 0);
  });

  test('mutations and external absolute URLs are never replayed', () async {
    final client = DioClient().dio;
    addTearDown(() => client.close(force: true));
    var attempts = 0;
    client.httpClientAdapter = _Adapter((request) async {
      attempts++;
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.connectionError,
      );
    });
    await expectLater(
      client.post<dynamic>('/api/v1/reviews'),
      throwsA(isA<DioException>()),
    );
    await expectLater(
      client.get<dynamic>('https://example.test/resource'),
      throwsA(isA<DioException>()),
    );
    expect(attempts, 2);
    expect(healthRequests, 0);
  });
}
