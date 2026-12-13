import 'package:cafind/data/datasources/cafe_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/data/models/cafe_model.dart';
import 'package:cafind/data/repositories/cafe_repository_impl.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:dio/dio.dart';

void main() {
  test('semantic search decodes review evidence and separate popular suggestions', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://example.test'));
    addTearDown(dio.close);
    final cafe = {
      'id': 'cafe-match',
      'name': 'Cafe Test',
      'address': 'Jl. Test',
      'latitude': -7.95,
      'longitude': 112.62,
      'rating': 4.0,
      'review_count': 10,
    };
    dio.interceptors.add(InterceptorsWrapper(onRequest: (option, handler) {
      handler.resolve(Response(requestOptions: option, data: {
        'results': [
          {
            ...cafe,
            'match_type': 'review',
            'review_excerpt': 'Suasananya romantis.',
            'review_published_at': '2026-10-11T14:04:28Z',
          },
        ],
        'popular': [{...cafe, 'id': 'cafe-popular'}],
      }));
    }));

    final repository = CafeRepositoryImpl(CafeRemoteDatasource(dio));
    final cafes = await repository.semanticSearch('kafe untuk kencan');

    expect(cafes.map((cafe) => cafe.searchMatch), [CafeSearchMatch.review, CafeSearchMatch.popular]);
    expect(cafes.first.reviewExcerpt, 'Suasananya romantis.');
    expect(cafes.first.reviewPublishedAt, DateTime.utc(2026, 10, 11, 14, 4, 28));
    expect(cafes.last.reviewExcerpt, isNull);
    expect(cafes.last.reviewPublishedAt, isNull);
  });

  group('CafeModel.fromJson — Backend Schema Compatibility Tests', () {
    test('parses exact live FastAPI backend response', () {
      final json = {
        'id': '4a89befb-a391-4520-abb6-2ba978119551',
        'name': 'Space.Co Coffee Shop',
        'address': 'Jl. Menur No.5, Lowokwaru, Kec. Lowokwaru, Kota Malang, Jawa Timur 65141',
        'latitude': -7.9549064,
        'longitude': 112.6309972,
        'rating': 5.0,
        'review_count': 103,
        'image_url': null,
        'opening_hours': null,
        'price_range': null,
        'categories': ['Kafe'],
        'absa': [],
      };

      final model = CafeModel.fromJson(json);

      expect(model.id, '4a89befb-a391-4520-abb6-2ba978119551');
      expect(model.name, 'Space.Co Coffee Shop');
      expect(model.rating, 5.0);
      expect(model.reviewCount, 103);
      expect(model.imageUrl, isNull);
      expect(model.openingHours, isNull);
      expect(model.priceRange, isNull);
      expect(model.categories, ['Kafe']);
      expect(model.absa, isEmpty);
    });

    test('parses snake_case opening_hours and price_range correctly', () {
      final json = {
        'id': 'cafe-123',
        'name': 'Test Roastery',
        'address': 'Jl. Ijen No. 10',
        'latitude': -7.97,
        'longitude': 112.62,
        'rating': 4.8,
        'review_count': 50,
        'image_url': 'https://example.com/image.jpg',
        'opening_hours': '08:00 - 22:00',
        'price_range': 'Rp 20.000 - Rp 50.000',
        'categories': ['WFC'],
        'absa': [
          {'aspect': 'wifi', 'sentiment': 'positive', 'confidence': 0.95}
        ],
      };

      final model = CafeModel.fromJson(json);

      expect(model.openingHours, '08:00 - 22:00');
      expect(model.priceRange, 'Rp 20.000 - Rp 50.000');
      expect(model.absa.first.aspect, 'wifi');
      expect(model.absa.first.sentiment, 'positive');
    });

    test('parses camelCase openingHours and priceRange gracefully', () {
      final json = {
        'id': 'cafe-456',
        'name': 'Camel Cafe',
        'address': 'Jl. Soekarno Hatta',
        'latitude': -7.94,
        'longitude': 112.61,
        'rating': 4.6,
        'reviewCount': 80,
        'imageUrl': 'https://example.com/cafe.jpg',
        'openingHours': '09:00 - 23:00',
        'priceRange': 'Rp 15.000 - Rp 35.000',
        'categories': ['Outdoor'],
        'absa': [],
      };

      final model = CafeModel.fromJson(json);

      expect(model.reviewCount, 80);
      expect(model.imageUrl, 'https://example.com/cafe.jpg');
      expect(model.openingHours, '09:00 - 23:00');
      expect(model.priceRange, 'Rp 15.000 - Rp 35.000');
    });

    test('rethrows with detailed debug error when required field is invalid', () {
      final badJson = {
        'id': 'bad-cafe',
        // missing required 'name' and 'address'
        'rating': 'not-a-number',
      };

      expect(() => CafeModel.fromJson(badJson), throwsA(isA<TypeError>()));
    });
  });
}
