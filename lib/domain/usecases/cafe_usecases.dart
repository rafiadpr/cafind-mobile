import '../entities/cafe_entity.dart';
import '../repositories/cafe_repository.dart';

/// Use case: fetch a paginated list of cafes.
class GetCafesUseCase {
  final CafeRepository _repository;
  const GetCafesUseCase(this._repository);

  Future<List<CafeEntity>> call({
    int page = 1,
    int limit = 20,
    bool shuffle = false,
  }) =>
      _repository.getCafes(page: page, limit: limit, shuffle: shuffle);
}

/// Use case: get a single cafe's full details.
class GetCafeByIdUseCase {
  final CafeRepository _repository;
  const GetCafeByIdUseCase(this._repository);

  Future<CafeEntity> call(String id) => _repository.getCafeById(id);
}

/// Use case: semantic search via SBERT.
/// The query is a free-form natural language description of what the user wants.
class SearchCafesUseCase {
  final CafeRepository _repository;
  const SearchCafesUseCase(this._repository);

  Future<List<CafeEntity>> call(String query) =>
      _repository.semanticSearch(query);
}

/// Use case: ABSA-based recommendation.
/// Accepts a list of desired aspect keywords and returns ranked cafes.
class GetRecommendationsUseCase {
  final CafeRepository _repository;
  const GetRecommendationsUseCase(this._repository);

  Future<List<CafeEntity>> call(List<String> aspects) =>
      _repository.getRecommendations(aspects);
}
