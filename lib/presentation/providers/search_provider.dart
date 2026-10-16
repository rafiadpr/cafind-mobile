import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/cafe_repository_impl.dart';
import '../../domain/entities/cafe_entity.dart';
import '../../domain/usecases/cafe_usecases.dart';

// --- Use Case Providers ---

final searchCafesUseCaseProvider = Provider((ref) {
  return SearchCafesUseCase(ref.watch(cafeRepositoryProvider));
});

final getRecommendationsUseCaseProvider = Provider((ref) {
  return GetRecommendationsUseCase(ref.watch(cafeRepositoryProvider));
});

// --- Search Query State ---
// Riverpod 3.x: StateProvider removed → use NotifierProvider instead.

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
  void clear() => state = '';
}

// --- Semantic Search Results ---

/// Executes a semantic SBERT search whenever the query changes.
/// Returns `AsyncValue<List<CafeEntity>>` — handles loading/error/data states.
///
/// TC-08: Returns an [emptyQueryError] flag instead of calling the API when
///        the query is blank.
final searchResultsProvider =
    AsyncNotifierProvider<SearchNotifier, List<CafeEntity>>(
  SearchNotifier.new,
);

class SearchNotifier extends AsyncNotifier<List<CafeEntity>> {
  @override
  Future<List<CafeEntity>> build() async => []; // Empty initially

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      // TC-08: Do NOT call the API; signal validation failure via AsyncError
      state = AsyncError(
        EmptySearchQueryException(),
        StackTrace.current,
      );
      return;
    }
    state = const AsyncLoading();
    final useCase = ref.read(searchCafesUseCaseProvider);
    state = await AsyncValue.guard(() => useCase(query.trim()));
  }

  void clear() => state = const AsyncData([]);
}

/// Thrown when the user submits an empty search query (TC-08).
class EmptySearchQueryException implements Exception {
  const EmptySearchQueryException();

  @override
  String toString() => 'EmptySearchQueryException';
}

// --- ABSA Recommendation State ---

/// Holds the currently selected aspect filters for ABSA-based recommendations.
// Riverpod 3.x: StateProvider<List<String>> removed → use NotifierProvider.
final selectedAspectsProvider =
    NotifierProvider<SelectedAspectsNotifier, List<String>>(
  SelectedAspectsNotifier.new,
);

class SelectedAspectsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  /// Toggle an aspect and return the updated list immediately.
  /// TC-10: Callers must use the returned list for the recommend() call
  /// to avoid the race condition where state hasn't propagated yet.
  List<String> toggle(String aspect) {
    if (state.contains(aspect)) {
      state = state.where((a) => a != aspect).toList();
    } else {
      state = [...state, aspect];
    }
    return state; // Return new state synchronously
  }

  void clear() => state = [];
}

final recommendationResultsProvider =
    AsyncNotifierProvider<RecommendationNotifier, List<CafeEntity>>(
  RecommendationNotifier.new,
);

class RecommendationNotifier extends AsyncNotifier<List<CafeEntity>> {
  @override
  Future<List<CafeEntity>> build() async => [];

  Future<void> recommend(List<String> aspects) async {
    if (aspects.isEmpty) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    final useCase = ref.read(getRecommendationsUseCaseProvider);
    state = await AsyncValue.guard(() => useCase(aspects));
  }
}
