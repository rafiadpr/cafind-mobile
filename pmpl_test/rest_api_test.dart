import 'package:cafind/core/constants/api_endpoints.dart';
import 'package:cafind/core/errors/failures.dart';
import 'package:cafind/core/network/dio_client.dart';
import 'package:cafind/data/datasources/cafe_remote_datasource.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const url = String.fromEnvironment('API_BASE_URL');
  late CafeRemoteDatasource source;

  setUpAll(() async {
    expect(url, startsWith('http://127.0.0.1:'));
    final client = DioClient();
    addTearDown(() => client.dio.close(force: true));
    final response = await client.dio.get<Map<String, dynamic>>('/health');
    expect(response.data?['env'], 'pmpl');
    source = CafeRemoteDatasource(client.dio);
  });

  test('Dio parses the live feed and detail with PostgreSQL ABSA', () async {
    final cafes = await source.getCafes(limit: 25, shuffle: true);
    expect(
      cafes.map((cafe) => cafe.name),
      unorderedEquals(['Kafe PMPL Utara', 'Kafe PMPL Selatan']),
    );
    final details = await source.getCafeById(
      cafes.singleWhere((cafe) => cafe.name.endsWith('Utara')).id,
    );
    expect(details.name, 'Kafe PMPL Utara');
    expect(details.absa, isNotEmpty);
  });

  test(
    'Dio parses semantic matches, ABSA evidence, and an empty filter',
    () async {
      final matches = await source.semanticSearch('Kafe PMPL Utara');
      expect(matches.single.cafe.name, 'Kafe PMPL Utara');
      expect(matches.single.match, CafeSearchMatch.name);
      final filtered = await source.getRecommendations([
        'wifi cepat',
        'harga murah',
      ]);
      expect(filtered.first.cafe.name, 'Kafe PMPL Utara');
      expect(filtered.first.matchesAll, isTrue);
      expect(
        filtered.first.evidence.map((item) => item.criterion),
        unorderedEquals(['wifi cepat', 'harga murah']),
      );
      expect(await source.getRecommendations(['zxq-pmpl-no-match']), isEmpty);
    },
  );

  test(
    'Dio maps backend validation and missing IDs to server failures',
    () async {
      await expectLater(
        source.semanticSearch('  '),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.statusCode,
            'status',
            422,
          ),
        ),
      );
      await expectLater(
        source.getCafeById('00000000-0000-0000-0000-000000000099'),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.statusCode,
            'status',
            404,
          ),
        ),
      );
    },
  );
}
