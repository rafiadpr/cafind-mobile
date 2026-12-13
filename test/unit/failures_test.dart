// TC-18 & TC-19 — Failure message tests
// Verifies that ConnectionFailure and TimeoutFailure carry the correct
// Indonesian error messages as specified in TS-05.
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/errors/failures.dart';

void main() {
  group('TS-05 — Error Handling: Failure messages', () {
    // ── TC-18 ─────────────────────────────────────────────────────────────
    group('TC-18 | ConnectionFailure', () {
      test('message is in Indonesian (Tidak ada koneksi internet)', () {
        const failure = ConnectionFailure();
        expect(
          failure.message,
          equals('Tidak ada koneksi internet'),
          reason: 'TC-18: App must show Indonesian offline message without crashing',
        );
      });

      test('ConnectionFailure is a subtype of Failure', () {
        const failure = ConnectionFailure();
        expect(failure, isA<Failure>());
      });

      test('two ConnectionFailure instances are equal (Equatable)', () {
        const a = ConnectionFailure();
        const b = ConnectionFailure();
        expect(a, equals(b));
      });
    });

    // ── TC-19 ─────────────────────────────────────────────────────────────
    group('TC-19 | TimeoutFailure', () {
      test('message contains timeout retry prompt in Indonesian', () {
        const failure = TimeoutFailure();
        expect(
          failure.message,
          equals('Koneksi ke server terputus/timeout, silakan coba lagi'),
          reason: 'TC-19: Timeout must show Indonesian retry message',
        );
      });

      test('TimeoutFailure is a subtype of Failure', () {
        const failure = TimeoutFailure();
        expect(failure, isA<Failure>());
      });

      test('two TimeoutFailure instances are equal (Equatable)', () {
        const a = TimeoutFailure();
        const b = TimeoutFailure();
        expect(a, equals(b));
      });
    });

    // ── Other failure types ────────────────────────────────────────────────
    group('ServerFailure', () {
      test('carries statusCode', () {
        const f = ServerFailure('Internal Server Error', statusCode: 500);
        expect(f.statusCode, 500);
        expect(f.message, contains('Internal Server Error'));
      });
    });

    group('NetworkFailure', () {
      test('carries custom message', () {
        const f = NetworkFailure('custom network error');
        expect(f.message, 'custom network error');
      });
    });
  });
}
