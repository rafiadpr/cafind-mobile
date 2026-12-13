import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cafind/data/repositories/search_history_repository.dart';
import 'package:cafind/domain/entities/search_history_entry.dart';
import 'package:cafind/domain/repositories/cafe_repository.dart';
import 'package:cafind/domain/usecases/cafe_usecases.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:cafind/presentation/providers/search_history_provider.dart';
import 'package:cafind/presentation/providers/search_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/search_history_fakes.dart';

class _CafeRepository extends Mock implements CafeRepository {}

SearchHistoryEntry _entry(String query, int minute) => SearchHistoryEntry(
  query: query,
  searchedAt: DateTime.utc(2026, 11, 12, 6, minute),
);

void main() {
  test(
    'history survives repository recreation and stays isolated by account',
    () async {
      final preferences = MemoryHistoryPreferences();
      final repository = SearchHistoryRepository(preferences);
      await repository.add('a', _entry('wifi cepat', 1));
      await repository.add('b', _entry('kopi enak', 2));
      final reopened = SearchHistoryRepository(preferences);
      expect((await reopened.load('a')).single.query, 'wifi cepat');
      expect((await reopened.load('b')).single.query, 'kopi enak');
      expect(await reopened.load('guest'), isEmpty);
      await reopened.clear('a');
      expect(await reopened.load('a'), isEmpty);
      expect((await reopened.load('b')).single.query, 'kopi enak');
    },
  );

  test(
    'parallel writes retain 50 newest queries without losing updates',
    () async {
      final repository = SearchHistoryRepository(MemoryHistoryPreferences());
      await Future.wait(
        List.generate(60, (i) => repository.add('a', _entry('query $i', i))),
      );
      final entries = await repository.load('a');
      expect(entries, hasLength(50));
      expect(entries.first.query, 'query 59');
      expect(entries.last.query, 'query 10');
    },
  );

  test(
    'duplicates keep newest submission even if older request finishes later',
    () async {
      final repository = SearchHistoryRepository(MemoryHistoryPreferences());
      await repository.add('a', _entry('Wifi cepat', 5));
      await repository.add('a', _entry(' wifi cepat ', 1));
      final entries = await repository.load('a');
      expect(entries, hasLength(1));
      expect(entries.single.searchedAt.minute, 5);
      await repository.remove('a', entries.single.key);
      expect(await repository.load('a'), isEmpty);
    },
  );

  test('only a non-anonymous Google account can access history', () {
    for (final user in [
      null,
      historyTestUser(guest: true),
      historyTestUser(provider: 'password'),
      historyTestUser(),
    ]) {
      final container = ProviderContainer(
        overrides: [currentUserProvider.overrideWithValue(user)],
      );
      expect(
        container.read(googleUserIdProvider),
        user != null &&
                !user.isAnonymous &&
                user.providerData.single.providerId == 'google.com'
            ? 'google-a'
            : null,
      );
      container.dispose();
    }
  });

  group('search history integration', () {
    late _CafeRepository cafes;
    late MemoryHistoryPreferences preferences;
    late SearchHistoryRepository history;

    ProviderContainer create({String? uid = 'a'}) {
      final container = ProviderContainer(
        overrides: [
          googleUserIdProvider.overrideWithValue(uid),
          searchHistoryRepositoryProvider.overrideWithValue(history),
          searchCafesUseCaseProvider.overrideWithValue(
            SearchCafesUseCase(cafes),
          ),
          getRecommendationsUseCaseProvider.overrideWithValue(
            GetRecommendationsUseCase(cafes),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    setUp(() {
      cafes = _CafeRepository();
      preferences = MemoryHistoryPreferences();
      history = SearchHistoryRepository(preferences);
      when(() => cafes.semanticSearch(any())).thenAnswer((_) async => []);
      when(() => cafes.getRecommendations(any())).thenAnswer((_) async => []);
    });

    test(
      'successful semantic and ABSA searches are saved and deduplicated',
      () async {
        final container = create();
        await container.read(searchResultsProvider.future);
        await container.read(recommendationResultsProvider.future);
        await container
            .read(searchResultsProvider.notifier)
            .search(' wifi cepat ');
        await container
            .read(searchResultsProvider.notifier)
            .search('wifi cepat');
        await container.read(recommendationResultsProvider.notifier).recommend([
          'kopi enak',
          'wifi cepat',
        ]);
        await container.read(recommendationResultsProvider.notifier).recommend([
          'wifi cepat',
          'kopi enak',
        ]);
        final entries = await history.load('a');
        expect(entries, hasLength(2));
        expect(entries.first.aspects, ['wifi cepat', 'kopi enak']);
        expect(entries.last.query, 'wifi cepat');
      },
    );

    test('guests can search but never write history', () async {
      final container = create(uid: null);
      await container.read(searchResultsProvider.future);
      await container.read(recommendationResultsProvider.future);
      await container.read(searchResultsProvider.notifier).search('wifi cepat');
      await container.read(recommendationResultsProvider.notifier).recommend([
        'wifi cepat',
      ]);
      expect(preferences.values, isEmpty);
      expect(container.read(searchResultsProvider).hasValue, isTrue);
      expect(await container.read(searchHistoryProvider.future), isEmpty);
    });

    test('empty and failed requests are not added to history', () async {
      final container = create();
      await container.read(searchResultsProvider.future);
      await container.read(searchResultsProvider.notifier).search('   ');
      when(() => cafes.semanticSearch(any())).thenThrow(Exception('offline'));
      await container.read(searchResultsProvider.notifier).search('wifi cepat');
      expect(await history.load('a'), isEmpty);
    });

    test(
      'history storage failure does not fail successful cafe search',
      () async {
        history = SearchHistoryRepository(
          MemoryHistoryPreferences(failWrites: true),
        );
        final container = create();
        await container.read(searchResultsProvider.future);
        await container
            .read(searchResultsProvider.notifier)
            .search('wifi cepat');
        expect(container.read(searchResultsProvider).hasValue, isTrue);
      },
    );

    test(
      'auth changes hide history immediately and keep accounts separate',
      () async {
        final users = StreamController<User?>();
        addTearDown(users.close);
        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => users.stream),
            searchHistoryRepositoryProvider.overrideWithValue(history),
          ],
        );
        addTearDown(container.dispose);
        final subscription = container.listen(searchHistoryProvider, (_, _) {});
        addTearDown(subscription.close);
        await history.add('a', _entry('wifi cepat', 1));
        users.add(historyTestUser(uid: 'a'));
        await Future<void>.delayed(Duration.zero);
        expect(
          (await container.read(searchHistoryProvider.future)).single.query,
          'wifi cepat',
        );
        users.add(historyTestUser(uid: 'b'));
        await Future<void>.delayed(Duration.zero);
        expect(await container.read(searchHistoryProvider.future), isEmpty);
        users.add(historyTestUser(guest: true));
        await Future<void>.delayed(Duration.zero);
        expect(await container.read(searchHistoryProvider.future), isEmpty);
      },
    );
  });
}
