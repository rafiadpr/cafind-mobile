// TC-11, TC-12 — Saved Cafes Provider tests
// Covers bookmark toggle logic: add, remove, idempotency, clear, persistence.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cafind/presentation/providers/saved_cafes_provider.dart';

class _MemorySavedPreferences extends Fake implements SharedPreferencesAsync {
  _MemorySavedPreferences({this.readGate});

  final Map<String, List<String>> values = {};
  final Completer<void>? readGate;

  @override
  Future<List<String>?> getStringList(
    String key, {
    Set<String>? allowList,
  }) async {
    if (readGate != null) {
      await readGate!.future;
    }
    final stored = values[key];
    return stored == null ? null : List<String>.of(stored);
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    values[key] = List<String>.of(value);
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

void main() {
  late ProviderContainer container;
  late _MemorySavedPreferences preferences;

  setUp(() {
    preferences = _MemorySavedPreferences();
    container = ProviderContainer(
      overrides: [
        savedCafesPreferencesProvider.overrideWithValue(preferences),
      ],
    );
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

  group('Persistence across app restarts', () {
    test('saved cafes are restored when app reopens', () async {
      container.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);

      container.read(savedCafesProvider.notifier).toggle('cafe-001');
      container.read(savedCafesProvider.notifier).toggle('cafe-002');
      await container.read(savedCafesProvider.notifier).flushPersistence();

      // Simulate closing and reopening the app with a fresh ProviderContainer.
      final restarted = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(restarted.dispose);

      restarted.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);

      expect(restarted.read(savedCafesProvider), ['cafe-001', 'cafe-002']);

      // Removing one cafe also persists across the next restart.
      restarted.read(savedCafesProvider.notifier).toggle('cafe-001');
      await restarted.read(savedCafesProvider.notifier).flushPersistence();

      final thirdRun = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(thirdRun.dispose);

      thirdRun.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);

      expect(thirdRun.read(savedCafesProvider), ['cafe-002']);
    });

    test('toggle before initial load merges with previously stored cafes', () async {
      final readGate = Completer<void>();
      final gatedPreferences = _MemorySavedPreferences(readGate: readGate);
      gatedPreferences.values['saved_cafes_v1:local'] = ['cafe-existing'];

      final fresh = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(gatedPreferences),
        ],
      );
      addTearDown(fresh.dispose);

      // User bookmarks a new cafe before async load completes.
      fresh.read(savedCafesProvider.notifier).toggle('cafe-new');
      expect(fresh.read(savedCafesProvider), ['cafe-new']);

      readGate.complete();
      await Future<void>.delayed(Duration.zero);
      await fresh.read(savedCafesProvider.notifier).flushPersistence();

      expect(
        fresh.read(savedCafesProvider),
        ['cafe-existing', 'cafe-new'],
      );
      expect(
        gatedPreferences.values['saved_cafes_v1:local'],
        ['cafe-existing', 'cafe-new'],
      );
    });

    test('clear persists empty state across restart', () async {
      preferences.values['saved_cafes_v1:local'] = ['cafe-001', 'cafe-002'];

      final first = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(first.dispose);

      first.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(first.read(savedCafesProvider), ['cafe-001', 'cafe-002']);

      first.read(savedCafesProvider.notifier).clear();
      await first.read(savedCafesProvider.notifier).flushPersistence();

      final second = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(second.dispose);

      second.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(second.read(savedCafesProvider), isEmpty);
    });

    test('different user keys store independent saved cafe lists', () async {
      final userA = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
          savedCafesStorageKeyProvider.overrideWithValue('saved_cafes_v1:userA'),
        ],
      );
      final userB = ProviderContainer(
        overrides: [
          savedCafesPreferencesProvider.overrideWithValue(preferences),
          savedCafesStorageKeyProvider.overrideWithValue('saved_cafes_v1:userB'),
        ],
      );
      addTearDown(userA.dispose);
      addTearDown(userB.dispose);

      userA.read(savedCafesProvider);
      userB.read(savedCafesProvider);
      await Future<void>.delayed(Duration.zero);

      userA.read(savedCafesProvider.notifier).toggle('cafe-A');
      userB.read(savedCafesProvider.notifier).toggle('cafe-B');
      await userA.read(savedCafesProvider.notifier).flushPersistence();
      await userB.read(savedCafesProvider.notifier).flushPersistence();

      expect(preferences.values['saved_cafes_v1:userA'], ['cafe-A']);
      expect(preferences.values['saved_cafes_v1:userB'], ['cafe-B']);
    });
  });
}
