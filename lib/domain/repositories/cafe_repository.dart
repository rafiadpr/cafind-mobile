import '../entities/cafe_entity.dart';

/// Abstract repository contract for Cafes.
/// The data layer provides the concrete implementation.
/// This inversion keeps the domain layer free of infrastructure concerns.
abstract class CafeRepository {
  /// Fetch a paginated list of all cafes.
  Future<List<CafeEntity>> getCafes({
    int page = 1,
    int limit = 20,
    bool shuffle = false,
  });

  /// Get full details for a single cafe by [id].
  Future<CafeEntity> getCafeById(String id);

  /// Semantic search using SBERT embeddings.
  /// [query] is a natural language query like "cafe with fast wifi and quiet".
  Future<List<CafeEntity>> semanticSearch(String query);

  /// ABSA-based recommendation.
  /// [aspects] is a list of desired aspects, e.g. ['wifi', 'harga murah'].
  Future<List<CafeEntity>> getRecommendations(List<String> aspects);
}
