// TC-10 — ABSA Filter / SelectedAspectsNotifier unit tests
// Verifies toggle returns updated state synchronously (race-condition fix).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/presentation/providers/search_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('TS-02 — TC-10 | ABSA Aspect Filter', () {
    test('initial selected aspects list is empty', () {
      expect(container.read(selectedAspectsProvider), isEmpty);
    });

    test('toggle adds an aspect and returns updated list synchronously', () {
      final updated = container
          .read(selectedAspectsProvider.notifier)
          .toggle('wifi cepat');
      expect(updated, contains('wifi cepat'));
      expect(updated, hasLength(1));
    });

    test('toggle removes an already-selected aspect', () {
      container.read(selectedAspectsProvider.notifier).toggle('harga murah');
      final updated =
          container.read(selectedAspectsProvider.notifier).toggle('harga murah');
      expect(updated, isNot(contains('harga murah')));
      expect(updated, isEmpty);
    });

    test('returned list equals provider state immediately (no race)', () {
      final returnedList = container
          .read(selectedAspectsProvider.notifier)
          .toggle('suasana nyaman');
      final providerState = container.read(selectedAspectsProvider);
      // TC-10: Returned list must match state synchronously
      expect(returnedList, equals(providerState));
    });

    test('multiple toggles build correct combined list', () {
      container.read(selectedAspectsProvider.notifier).toggle('wifi cepat');
      container.read(selectedAspectsProvider.notifier).toggle('kopi enak');
      container.read(selectedAspectsProvider.notifier).toggle('cocok kerja');

      final state = container.read(selectedAspectsProvider);
      expect(state, containsAll(['wifi cepat', 'kopi enak', 'cocok kerja']));
      expect(state, hasLength(3));
    });

    test('clear() resets selected aspects to empty', () {
      container.read(selectedAspectsProvider.notifier).toggle('wifi cepat');
      container.read(selectedAspectsProvider.notifier).clear();
      expect(container.read(selectedAspectsProvider), isEmpty);
    });
  });
}
