import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/cafe_repository_impl.dart';
import '../../domain/entities/cafe_entity.dart';
import '../../domain/entities/search_history_entry.dart';
import '../../domain/usecases/cafe_usecases.dart';
import 'search_history_provider.dart';

// --- Use Case Providers ---

final searchCafesUseCaseProvider = Provider((ref) {
  return SearchCafesUseCase(ref.watch(cafeRepositoryProvider));
});

final getRecommendationsUseCaseProvider = Provider((ref) {
  return GetRecommendationsUseCase(ref.watch(cafeRepositoryProvider));
});

// --- Search Query State ---
// Riverpod 3.x: StateProvider removed → use NotifierProvider instead.

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
  void clear() => state = '';
}

// --- Semantic Search Results ---

final searchResultsProvider =
    AsyncNotifierProvider<SearchNotifier, List<CafeEntity>>(SearchNotifier.new);

class SearchNotifier extends AsyncNotifier<List<CafeEntity>> {
  int _requestVersion = 0;

  @override
  Future<List<CafeEntity>> build() async => []; // Empty initially

  Future<void> search(String query) async {
    final requestVersion = ++_requestVersion;
    final submittedQuery = query.trim();
    ref.read(searchQueryProvider.notifier).set(submittedQuery);
    if (submittedQuery.isEmpty) {
      state = AsyncError(EmptySearchQueryException(), StackTrace.current);
      return;
    }
    final uid = ref.read(googleUserIdProvider);
    final searchedAt = DateTime.now();
    state = const AsyncLoading();
    final useCase = ref.read(searchCafesUseCaseProvider);
    final result = await AsyncValue.guard(() => useCase(submittedQuery));
    if (!ref.mounted || requestVersion != _requestVersion) return;
    state = result;
    if (result.hasValue) {
      await saveSearchHistory(
        ref,
        uid,
        SearchHistoryEntry(query: submittedQuery, searchedAt: searchedAt),
      );
    }
  }

  void clear() {
    _requestVersion++;
    ref.read(searchQueryProvider.notifier).clear();
    state = const AsyncData([]);
  }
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

  void set(List<String> aspects) => state = List.unmodifiable(aspects);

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
  int _requestVersion = 0;

  @override
  Future<List<CafeEntity>> build() async => [];

  Future<void> recommend(List<String> aspects) async {
    final requestVersion = ++_requestVersion;
    if (aspects.isEmpty) {
      state = const AsyncData([]);
      return;
    }
    final uid = ref.read(googleUserIdProvider);
    final searchedAt = DateTime.now();
    final selected = List<String>.of(aspects);
    state = const AsyncLoading();
    final useCase = ref.read(getRecommendationsUseCaseProvider);
    final result = await AsyncValue.guard(() => useCase(selected));
    if (!ref.mounted || requestVersion != _requestVersion) return;
    state = result;
    if (result.hasValue) {
      await saveSearchHistory(
        ref,
        uid,
        SearchHistoryEntry(
          query: selected.join(', '),
          aspects: selected,
          searchedAt: searchedAt,
        ),
      );
    }
  }
}
