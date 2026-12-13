import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cafind/data/repositories/cafe_repository_impl.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/domain/repositories/cafe_repository.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';

class MockCafeRepository extends Mock implements CafeRepository {}

CafeEntity _makeCafe(String id, String name) => CafeEntity(
      id: id,
      name: name,
      address: 'Jl. Malang $id',
      latitude: -7.96,
      longitude: 112.63,
      rating: 4.8,
      reviewCount: 50,
    );

void main() {
  late MockCafeRepository mockRepo;
  late ProviderContainer container;

  final standardCafes = [
    _makeCafe('c-1', 'Top Rated Cafe A'),
    _makeCafe('c-2', 'Top Rated Cafe B'),
  ];

  final shuffledCafes = [
    _makeCafe('c-9', 'Hidden Gem Cafe X'),
    _makeCafe('c-4', 'Cozy Spot Cafe Y'),
  ];

  setUp(() {
    mockRepo = MockCafeRepository();

    when(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: false))
        .thenAnswer((_) async => standardCafes);

    when(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: true))
        .thenAnswer((_) async => shuffledCafes);

    container = ProviderContainer(
      overrides: [
        cafeRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('Cafe Feed Shuffle & Random Refresh Tests', () {
    test('Initial build loads standard feed with shuffle=false', () async {
      final initialCafes = await container.read(cafeListProvider.future);

      expect(initialCafes.length, 2);
      expect(initialCafes.first.name, 'Top Rated Cafe A');
      verify(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: false)).called(1);
      verifyNever(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: true));
    });

    test('refreshRandomFeed() calls repository with shuffle=true and updates state', () async {
      // First ensure initial state loaded
      await container.read(cafeListProvider.future);

      // Call refreshRandomFeed()
      await container.read(cafeListNotifierProvider.notifier).refreshRandomFeed();

      final updatedCafes = container.read(cafeListProvider).value!;
      expect(updatedCafes.length, 2);
      expect(updatedCafes.first.name, 'Hidden Gem Cafe X');
      expect(updatedCafes.last.name, 'Cozy Spot Cafe Y');

      verify(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: true)).called(1);
    });

    test('Standard refresh() calls repository with shuffle=false and resets order', () async {
      await container.read(cafeListProvider.future);
      await container.read(cafeListNotifierProvider.notifier).refreshRandomFeed();

      // Trigger standard refresh
      await container.read(cafeListNotifierProvider.notifier).refresh(shuffle: false);

      final resetCafes = container.read(cafeListProvider).value!;
      expect(resetCafes.first.name, 'Top Rated Cafe A');
      verify(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: false)).called(2);
    });
  });
  test('map refresh requests a shuffled page and recovers from a failed refresh', () async {
    when(() => mockRepo.getCafes(page: 1, limit: 25, shuffle: false))
        .thenAnswer((_) async => standardCafes);
    final failure = StateError('network unavailable');
    when(() => mockRepo.getCafes(page: 1, limit: 25, shuffle: true))
        .thenThrow(failure);

    expect(await container.read(mapCafesProvider.future), standardCafes);
    final map = container.read(mapCafesProvider.notifier);
    await map.refresh();
    expect(container.read(mapCafesProvider).error, same(failure));

    when(() => mockRepo.getCafes(page: 1, limit: 25, shuffle: true))
        .thenAnswer((_) async => shuffledCafes);
    await map.refresh();
    expect(container.read(mapCafesProvider).value, shuffledCafes);
    verify(() => mockRepo.getCafes(page: 1, limit: 25, shuffle: true)).called(2);
  });
  test('initial feed failure completes so the user can retry', () async {
    final failure = StateError('network unavailable');
    when(() => mockRepo.getCafes(page: 1, limit: 20, shuffle: false))
        .thenThrow(failure);

    await expectLater(
      container.read(cafeListProvider.future).timeout(const Duration(seconds: 2)),
      throwsA(same(failure)),
    );
    expect(container.read(cafeListProvider).error, same(failure));

    final feed = container.read(cafeListProvider.notifier);
    await feed.refreshRandomFeed();
    expect(container.read(cafeListProvider).value, shuffledCafes);
  });
}
