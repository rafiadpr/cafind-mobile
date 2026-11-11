import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/cafe_entity.dart';
import '../../domain/repositories/cafe_repository.dart';
import '../datasources/cafe_remote_datasource.dart';
import '../models/cafe_model.dart';

/// Concrete implementation of [CafeRepository].
/// Orchestrates datasource calls and maps data models → domain entities.
class CafeRepositoryImpl implements CafeRepository {
  final CafeRemoteDatasource _datasource;
  const CafeRepositoryImpl(this._datasource);

  @override
  Future<List<CafeEntity>> getCafes({
    int page = 1,
    int limit = 20,
    bool shuffle = false,
  }) async {
    final models = await _datasource.getCafes(
      page: page,
      limit: limit,
      shuffle: shuffle,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<CafeEntity> getCafeById(String id) async {
    final model = await _datasource.getCafeById(id);
    return model.toEntity();
  }

  @override
  Future<List<CafeEntity>> semanticSearch(String query) async {
    final models = await _datasource.semanticSearch(query);
    return models
        .map(
          (item) => item.cafe.toEntity(
            searchMatch: item.match,
            reviewExcerpt: item.reviewExcerpt,
            reviewPublishedAt: item.reviewPublishedAt,
          ),
        )
        .toList();
  }

  @override
  Future<List<CafeEntity>> getRecommendations(List<String> aspects) async {
    final models = await _datasource.getRecommendations(aspects);
    return [
      for (final item in models)
        item.cafe.toEntity(
          matchesAllCriteria: item.matchesAll,
          criterionEvidence: item.evidence,
        ),
    ];
  }
}

// --- Riverpod Provider ---

final cafeRepositoryProvider = Provider<CafeRepository>((ref) {
  final datasource = ref.watch(cafeRemoteDatasourceProvider);
  return CafeRepositoryImpl(datasource);
});
