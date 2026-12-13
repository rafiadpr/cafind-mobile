// TC-11, TC-12 — Saved Cafes Provider tests
// Covers bookmark toggle logic: add, remove, idempotency, clear.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/presentation/providers/saved_cafes_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('TS-03 — TC-11 | Saving a cafe to favorites', () {
    test('initially the saved list is empty', () {
      final saved = container.read(savedCafesProvider);
      expect(saved, isEmpty);
    });

    test('toggle adds a new cafe ID to saved list', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      final saved = container.read(savedCafesProvider);
      expect(saved, contains('cafe-001'));
      expect(saved.length, 1);
    });

    test('toggle returns true when cafe was added', () {
      final added = container.read(savedCafesProvider.notifier).toggle('cafe-002');
      expect(added, isTrue);
    });

    test('toggle removes cafe ID if already saved', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      final saved = container.read(savedCafesProvider);
      expect(saved, isNot(contains('cafe-001')));
    });

    test('toggle returns false when cafe was removed', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      final removed = container.read(savedCafesProvider.notifier).toggle('cafe-001');
      expect(removed, isFalse);
    });

    test('multiple cafes can be saved simultaneously', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      container.read(savedCafesProvider.notifier).toggle('cafe-002');
      container.read(savedCafesProvider.notifier).toggle('cafe-003');
      final saved = container.read(savedCafesProvider);
      expect(saved, containsAll(['cafe-001', 'cafe-002', 'cafe-003']));
    });

    test('isSaved returns correct value', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      expect(
        container.read(savedCafesProvider.notifier).isSaved('cafe-001'),
        isTrue,
      );
      expect(
        container.read(savedCafesProvider.notifier).isSaved('cafe-002'),
        isFalse,
      );
    });
  });

  group('TS-03 — TC-12 | Browsing saved cafes list', () {
    test('saved list contains all toggled IDs', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      container.read(savedCafesProvider.notifier).toggle('cafe-004');
      final saved = container.read(savedCafesProvider);
      expect(saved.length, 2);
      expect(saved, containsAll(['cafe-001', 'cafe-004']));
    });

    test('clear() empties the saved list', () {
      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      container.read(savedCafesProvider.notifier).toggle('cafe-002');
      container.read(savedCafesProvider.notifier).clear();
      final saved = container.read(savedCafesProvider);
      expect(saved, isEmpty);
    });
  });
}
