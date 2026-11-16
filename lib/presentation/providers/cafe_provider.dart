import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/cafe_repository_impl.dart';
import '../../domain/entities/cafe_entity.dart';
import '../../domain/usecases/cafe_usecases.dart';

// --- Use Case Providers ---
final getCafesUseCaseProvider = Provider((ref) {
  return GetCafesUseCase(ref.watch(cafeRepositoryProvider));
});

final getCafeByIdUseCaseProvider = Provider((ref) {
  return GetCafeByIdUseCase(ref.watch(cafeRepositoryProvider));
});

// --- Cafe List Provider ---
/// AsyncNotifier that fetches and holds the cafe list with pagination support.
final cafeListProvider = AsyncNotifierProvider<CafeListNotifier, List<CafeEntity>>(
  CafeListNotifier.new,
  retry: (_, _) => null,
);

/// Alias for compatibility with cafeListNotifierProvider naming
final cafeListNotifierProvider = cafeListProvider;

class CafeListNotifier extends AsyncNotifier<List<CafeEntity>> {
  int _page = 1;
  bool _hasMore = true;
  bool _isShuffled = false;

  @override
  Future<List<CafeEntity>> build() async {
    _page = 1;
    _hasMore = true;
    _isShuffled = false;
    try {
      debugPrint('📡 [cafeListProvider] Fetching initial cafe list (page: 1)...');
      final cafes = await _fetchPage(shuffle: false);
      debugPrint('✅ [cafeListProvider] Successfully fetched ${cafes.length} cafes.');
      return cafes;
    } catch (e, stackTrace) {
      debugPrint('🛑 [cafeListProvider] Failed to fetch cafe list: $e');
      debugPrint('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  Future<List<CafeEntity>> _fetchPage({bool shuffle = false}) async {
    final useCase = ref.read(getCafesUseCaseProvider);
    final cafes = await useCase(page: _page, limit: 20, shuffle: shuffle);
    if (cafes.isEmpty) _hasMore = false;
    return cafes;
  }

  /// Load next page and append to existing list.
  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    final current = state.value ?? [];
    _page++;
    try {
      debugPrint('📡 [cafeListProvider] Loading more cafes (page: $_page, shuffled: $_isShuffled)...');
      final next = await _fetchPage(shuffle: _isShuffled);
      state = AsyncData([...current, ...next]);
      debugPrint('✅ [cafeListProvider] Loaded ${next.length} additional cafes.');
    } catch (e, stackTrace) {
      debugPrint('🛑 [cafeListProvider.loadMore] Error fetching page $_page: $e');
      debugPrint('   StackTrace: $stackTrace');
      state = AsyncError(e, stackTrace);
    }
  }

  /// Standard pull-to-refresh: reset and reload from page 1.
  Future<void> refresh({bool shuffle = false}) async {
    if (shuffle) {
      return refreshRandomFeed();
    }
    debugPrint('🔄 [cafeListProvider] Refreshing cafe list (standard)...');
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }
    _page = 1;
    _hasMore = true;
    _isShuffled = false;
    try {
      final cafes = await _fetchPage(shuffle: false);
      state = AsyncData(cafes);
      debugPrint('✅ [cafeListProvider] Refresh complete with ${cafes.length} cafes.');
    } catch (e, stackTrace) {
      debugPrint('🛑 [cafeListProvider.refresh] Refresh failed: $e');
      debugPrint('   StackTrace: $stackTrace');
      state = AsyncError(e, stackTrace);
      rethrow;
    }
  }

  /// Explicit random feed refresh: reset and reload with randomized order.
  Future<void> refreshRandomFeed() async {
    debugPrint('🎲 [cafeListProvider] Refreshing cafe list with randomized/shuffled feed...');
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }
    _page = 1;
    _hasMore = true;
    _isShuffled = true;
    try {
      final cafes = await _fetchPage(shuffle: true);
      state = AsyncData(cafes);
      debugPrint('✅ [cafeListProvider] Random feed refresh complete with ${cafes.length} cafes.');
    } catch (e, stackTrace) {
      debugPrint('🛑 [cafeListProvider.refreshRandomFeed] Random refresh failed: $e');
      debugPrint('   StackTrace: $stackTrace');
      state = AsyncError(e, stackTrace);
      rethrow;
    }
  }
}

// --- Map Cafes Provider ---
/// Loads the cafes displayed on MapScreen.
final mapCafesProvider = AsyncNotifierProvider<MapCafesNotifier, List<CafeEntity>>(
  MapCafesNotifier.new,
);

class MapCafesNotifier extends AsyncNotifier<List<CafeEntity>> {
  static const _mapCafeLimit = 25;

  @override
  Future<List<CafeEntity>> build() async {
    try {
      debugPrint(
        '🗺️ [mapCafesProvider] Fetching cafes for map markers (limit: $_mapCafeLimit)...',
      );
      final useCase = ref.read(getCafesUseCaseProvider);
      final cafes = await useCase(page: 1, limit: _mapCafeLimit);
      debugPrint('✅ [mapCafesProvider] Successfully loaded ${cafes.length} cafes for map markers.');
      return cafes;
    } catch (e, stackTrace) {
      debugPrint('🛑 [mapCafesProvider] Failed to fetch map cafes: $e');
      debugPrint('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// Refresh map markers with a random selection of cafes.
  Future<void> refresh() async {
    debugPrint('🔄 [mapCafesProvider] Refreshing map cafes...');
    if (state.hasError || !state.hasValue) {
      state = const AsyncLoading();
    }
    try {
      final useCase = ref.read(getCafesUseCaseProvider);
      final cafes = await useCase(page: 1, limit: _mapCafeLimit, shuffle: true);
      state = AsyncData(cafes);
      debugPrint('✅ [mapCafesProvider] Refresh complete with ${cafes.length} cafes.');
    } catch (e, stackTrace) {
      debugPrint('🛑 [mapCafesProvider.refresh] Refresh failed: $e');
      debugPrint('   StackTrace: $stackTrace');
      state = AsyncError(e, stackTrace);
    }
  }
}

// --- Cafe Detail Provider ---
/// Riverpod 3.x pattern for parameterized fetching (replacing FamilyAsyncNotifier)
final cafeDetailProvider = AsyncNotifierProvider.family<CafeDetailNotifier, CafeEntity, String>(
  CafeDetailNotifier.new,
);

class CafeDetailNotifier extends AsyncNotifier<CafeEntity> {
  final String cafeId;
  CafeDetailNotifier(this.cafeId);

  @override
  Future<CafeEntity> build() async {
    try {
      debugPrint('📡 [cafeDetailProvider] Fetching cafe detail for ID: $cafeId...');
      final useCase = ref.read(getCafeByIdUseCaseProvider);
      final cafe = await useCase(cafeId);
      debugPrint('✅ [cafeDetailProvider] Successfully fetched detail for "${cafe.name}".');
      return cafe;
    } catch (e, stackTrace) {
      debugPrint('🛑 [cafeDetailProvider] Error fetching cafe ($cafeId): $e');
      debugPrint('   StackTrace: $stackTrace');
      rethrow;
    }
  }
}
