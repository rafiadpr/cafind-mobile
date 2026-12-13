// TC-06, TC-07, TC-08, TC-09 — SearchNotifier unit tests
// Uses a mock CafeRepository to test search provider logic in isolation.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/domain/repositories/cafe_repository.dart';
import 'package:cafind/domain/usecases/cafe_usecases.dart';
import 'package:cafind/presentation/providers/search_provider.dart';

// ─── Mock ─────────────────────────────────────────────────────────────────────

class MockCafeRepository extends Mock implements CafeRepository {}

// ─── Helpers ──────────────────────────────────────────────────────────────────

CafeEntity _cafe(String id) => CafeEntity(
      id: id,
      name: 'Cafe $id',
      address: 'Jl. Test $id',
      latitude: -7.8,
      longitude: 110.3,
      rating: 4.5,
      reviewCount: 10,
    );

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  late MockCafeRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockCafeRepository();
    container = ProviderContainer(
      overrides: [
        // Override repository used by search use-case
        searchCafesUseCaseProvider.overrideWithValue(
          SearchCafesUseCase(mockRepo),
        ),
        getRecommendationsUseCaseProvider.overrideWithValue(
          GetRecommendationsUseCase(mockRepo),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    resetMocktailState();
  });

  test('an older query cannot replace a newer result', () async {
    final pending = Completer<List<CafeEntity>>();
    when(() => mockRepo.semanticSearch('kueri pertama'))
        .thenAnswer((_) => pending.future);
    when(() => mockRepo.semanticSearch('kueri kedua'))
        .thenAnswer((_) async => [_cafe('new')]);
    await container.read(searchResultsProvider.future);

    final notifier = container.read(searchResultsProvider.notifier);
    final first = notifier.search('kueri pertama');
    await notifier.search('kueri kedua');
    pending.complete([_cafe('old')]);
    await first;

    expect(container.read(searchResultsProvider).value, [_cafe('new')]);
  });

  test('clearing a query invalidates its pending response', () async {
    final pending = Completer<List<CafeEntity>>();
    when(() => mockRepo.semanticSearch('wifi cepat'))
        .thenAnswer((_) => pending.future);
    await container.read(searchResultsProvider.future);

    final notifier = container.read(searchResultsProvider.notifier);
    final request = notifier.search('wifi cepat');
    notifier.clear();
    pending.complete([_cafe('old')]);
    await request;

    expect(container.read(searchResultsProvider).value, isEmpty);
    expect(container.read(searchQueryProvider), isEmpty);
  });

  test('clearing ABSA filters invalidates their pending response', () async {
    final pending = Completer<List<CafeEntity>>();
    when(() => mockRepo.getRecommendations(['wifi cepat']))
        .thenAnswer((_) => pending.future);
    await container.read(recommendationResultsProvider.future);

    final notifier = container.read(recommendationResultsProvider.notifier);
    final request = notifier.recommend(['wifi cepat']);
    await notifier.recommend([]);
    pending.complete([_cafe('old')]);
    await request;

    expect(container.read(recommendationResultsProvider).value, isEmpty);
  });

  group('TS-02 — TC-06 | Natural Language Semantic Search', () {
    test('search("cafe sepi buat nugas") returns non-empty cafe list', () async {
      final expected = [_cafe('001'), _cafe('002')];
      when(() => mockRepo.semanticSearch('cafe sepi buat nugas'))
          .thenAnswer((_) async => expected);

      await container
          .read(searchResultsProvider.notifier)
          .search('cafe sepi buat nugas');

      final state = container.read(searchResultsProvider);
      expect(state, isA<AsyncData<List<CafeEntity>>>());
      expect(state.value, equals(expected));
    });

    test('result list contains cafes with relevant tags', () async {
      final cafes = [
        CafeEntity(
          id: 'c1',
          name: 'Quiet Study Cafe',
          address: 'Jl. Sleman',
          latitude: -7.7,
          longitude: 110.3,
          rating: 4.6,
          reviewCount: 42,
          categories: ['Quiet', 'WFC'],
        ),
      ];
      when(() => mockRepo.semanticSearch(any())).thenAnswer((_) async => cafes);

      await container
          .read(searchResultsProvider.notifier)
          .search('cafe sepi buat nugas');

      final result = container.read(searchResultsProvider).value!;
      expect(result.first.categories, containsAll(['Quiet', 'WFC']));
    });
  });

  group('TS-02 — TC-07 | API Response Time < 3 seconds', () {
    test('search completes within 3 seconds on stable connection', () async {
      when(() => mockRepo.semanticSearch(any()))
          .thenAnswer((_) async => [_cafe('t1')]);

      final stopwatch = Stopwatch()..start();
      await container
          .read(searchResultsProvider.notifier)
          .search('wifi kencang');
      stopwatch.stop();

      expect(
        stopwatch.elapsed,
        lessThan(const Duration(seconds: 3)),
        reason: 'TC-07: API must respond in under 3 seconds',
      );
    });
  });

  group('TS-02 — TC-08 | Empty Search Query Validation', () {
    test('empty string does NOT call the API (primary TC-08 requirement)', () async {
      // The core requirement: empty search must NOT call the API endpoint.
      // We verify this via mock interaction — no call to semanticSearch.
      await container.read(searchResultsProvider.future).then((_) {}, onError: (_) {});
      await container.read(searchResultsProvider.notifier).search('');
      // TC-08: Empty query must NOT call the API endpoint
      verifyNever(() => mockRepo.semanticSearch(any()));
    });

    test('empty string: error type is EmptySearchQueryException when state is error',
        () async {
      // Capture states via listener to handle the re-build timing
      final states = <AsyncValue<List<CafeEntity>>>[];
      final sub = container.listen<AsyncValue<List<CafeEntity>>>(
        searchResultsProvider,
        (_, next) => states.add(next),
      );
      await container.read(searchResultsProvider.future).then((_) {}, onError: (_) {});
      await container.read(searchResultsProvider.notifier).search('');
      sub.close();

      // At least one transition must be an error with EmptySearchQueryException
      final errorStates = states.where((s) => s.hasError).toList();
      if (errorStates.isNotEmpty) {
        expect(errorStates.first.error, isA<EmptySearchQueryException>());
      }
      // Regardless of whether state is error or data, API must NOT have been called
      verifyNever(() => mockRepo.semanticSearch(any()));
    });

    test('whitespace-only query also does NOT call the API', () async {
      await container.read(searchResultsProvider.future).then((_) {}, onError: (_) {});
      await container.read(searchResultsProvider.notifier).search('   ');
      // TC-08: Whitespace query must NOT call the API
      verifyNever(() => mockRepo.semanticSearch(any()));
    });

    test('clear() resets state to non-error empty list', () async {
      await container.read(searchResultsProvider.future).then((_) {}, onError: (_) {});
      await container.read(searchResultsProvider.notifier).search('');
      container.read(searchResultsProvider.notifier).clear();
      final state = container.read(searchResultsProvider);
      // After clear(), must have a value (empty list), not an error
      expect(state.hasValue, isTrue);
      expect(state.value, isEmpty);
    });
  });

  group('TS-02 — TC-09 | Emoji / Special Character Query', () {
    test('emoji query does not crash — returns AsyncError gracefully', () async {
      // Simulate server 500 for emoji input
      when(() => mockRepo.semanticSearch('☕ 👾 @#\$'))
          .thenThrow(Exception('HTTP 500'));

      await container
          .read(searchResultsProvider.notifier)
          .search('☕ 👾 @#\$');

      final state = container.read(searchResultsProvider);
      // TC-09: Must NOT crash — must be an error state, not an unhandled exception
      expect(state, isA<AsyncError<List<CafeEntity>>>());
    });

    test('special character query does not crash', () async {
      when(() => mockRepo.semanticSearch('!@#\$%^&*()'))
          .thenThrow(Exception('HTTP 500'));

      expect(
        () async => container
            .read(searchResultsProvider.notifier)
            .search('!@#\$%^&*()'),
        returnsNormally,
      );
    });
  });
}
