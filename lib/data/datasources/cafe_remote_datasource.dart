import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/failures.dart';
import '../../core/network/dio_client.dart';
import '../models/cafe_model.dart';

/// Remote datasource — all raw HTTP calls for cafes live here.
/// Returns data models (not domain entities); mapping happens in the repository.
class CafeRemoteDatasource {
  final Dio _dio;
  const CafeRemoteDatasource(this._dio);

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

  /// POST /search — sends a natural language query; backend uses SBERT for
  /// cosine similarity ranking over the pre-computed embedding index.
  Future<List<CafeModel>> semanticSearch(String query) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.search,
        data: {'query': query},
      );
      final List<dynamic> data = response.data['results'] ?? response.data;
      return data.map((e) => CafeModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.semanticSearch] DioException: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.semanticSearch] Parse / Unexpected Error: $e\n$st');
      throw ParseFailure('Failed to parse search results: $e');
    }
  }

  /// POST /recommend — sends desired aspect keywords; backend runs IndoBERT
  /// ABSA inference to find cafes matching the requested aspects positively.
  Future<List<CafeModel>> getRecommendations(List<String> aspects) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.recommend,
        data: {'aspects': aspects},
      );
      final List<dynamic> data = response.data['recommendations'] ?? response.data;
      return data.map((e) => CafeModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('🚨 [CafeRemoteDatasource.getRecommendations] DioException: ${e.message} | Inner: ${e.error} | Type: ${e.type}');
      throw DioClient.handleDioError(e);
    } catch (e, st) {
      debugPrint('🚨 [CafeRemoteDatasource.getRecommendations] Parse / Unexpected Error: $e\n$st');
      throw ParseFailure('Failed to parse recommendations: $e');
    }

  }
}

// --- Riverpod Provider ---

final cafeRemoteDatasourceProvider = Provider<CafeRemoteDatasource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CafeRemoteDatasource(dioClient.dio);
});
