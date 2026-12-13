import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/cafe_entity.dart';
import '../models/cafe_model.dart';

/// Remote datasource — all raw HTTP calls for cafes live here.
/// Returns data models (not domain entities); mapping happens in the repository.
class CafeRemoteDatasource {
  final Dio _dio;
  const CafeRemoteDatasource(this._dio);

  Future<CafeNotificationSuggestion?> getNotificationSuggestion({
    required double latitude,
    required double longitude,
    required DateTime deliverAt,
    required String? previousCafeId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.cafeNotificationSuggestion,
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'deliver_at': deliverAt.toUtc().toIso8601String(),
        'previous_cafe_id': previousCafeId,
      },
      options: Options(
        connectTimeout: const Duration(seconds: 5),
        sendTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    final data = response.data;
    if (data == null) return null;
    return (
      id: data['cafe_id'] as String,
      name: data['name'] as String,
      kind: data['kind'] as String,
      promoSummary: data['promo_summary'] as String?,
    );
  }

  Future<List<CafeModel>> getCafes({
    int page = 1,
    int limit = 20,
    bool shuffle = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (shuffle) {
        queryParams['shuffle'] = true;
      }
      final response = await _dio.get(
        ApiEndpoints.cafes,
        queryParameters: queryParams,
      );
      final List<dynamic> data = response.data['data'] ?? response.data;
      return data.map((e) => CafeModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.getCafes] DioException: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.getCafes] Parse / Unexpected Error: $e\n$st');
      throw ParseFailure('Failed to parse cafes: $e');
    }
  }

  Future<CafeModel> getCafeById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.cafeDetail(id));
      return CafeModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.getCafeById] DioException for ID $id: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.getCafeById] Parse / Unexpected Error for ID $id: $e\n$st');
      throw ParseFailure('Failed to parse cafe detail: $e');
    }
  }

  Future<List<CafeSearchItemModel>> semanticSearch(String query) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.search,
        data: {'query': query},
      );
      final data = response.data as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>;
      final popular = data['popular'] as List<dynamic>?;
      final matchNames = CafeSearchMatch.values.asNameMap();
      return [
        for (final item in results.cast<Map<String, dynamic>>())
          (
            cafe: CafeModel.fromJson(item),
            match: matchNames[item['match_type']] ??
                (throw const FormatException('Search result has no match type')),
            reviewExcerpt: item['review_excerpt'] as String?,
            reviewPublishedAt: switch (item['review_published_at']) {
              final String date => DateTime.tryParse(date),
              _ => null,
            },
          ),
        for (final item in (popular ?? []).cast<Map<String, dynamic>>())
          (
            cafe: CafeModel.fromJson(item),
            match: CafeSearchMatch.popular,
            reviewExcerpt: null,
            reviewPublishedAt: null,
          ),
      ];
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.semanticSearch] DioException: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.semanticSearch] Parse / Unexpected Error: $e\n$st');
      throw ParseFailure('Failed to parse search results: $e');
    }
  }

  /// Ranks cafes using the requested aspects and stored review sentiment scores.
  Future<List<({CafeModel cafe, bool matchesAll, List<CafeCriterionEvidence> evidence})>>
      getRecommendations(List<String> aspects) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.recommend,
        data: {'aspects': aspects},
      );
      final items = (response.data['recommendations'] as List)
          .cast<Map<String, dynamic>>();
      return [
        for (final item in items)
          (
            cafe: CafeModel.fromJson(item),
            matchesAll: item['matches_all'] as bool,
            evidence: [
              for (final entry in (item['review_evidence'] as List)
                  .cast<Map<String, dynamic>>())
                CafeCriterionEvidence(
                  entry['criterion'] as String,
                  entry['excerpt'] as String,
                  DateTime.parse(entry['published_at'] as String),
                ),
            ],
          ),
      ];
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.getRecommendations] DioException: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.getRecommendations] Parse / Unexpected Error: $e\n$st');
      throw ParseFailure('Failed to parse recommendations: $e');
    }

  }
}

typedef CafeNotificationSuggestion = ({
  String id,
  String name,
  String kind,
  String? promoSummary,
});

// --- Riverpod Provider ---

final cafeRemoteDatasourceProvider = Provider<CafeRemoteDatasource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CafeRemoteDatasource(dioClient.dio);
});
