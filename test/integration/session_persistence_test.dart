import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';

class _MockUser extends Mock implements User {
  @override
  bool get isAnonymous => false;
  @override
  String get uid => 'test-uid-123';
  @override
  String? get displayName => 'Test User';
  @override
  String? get email => 'test@example.com';
  @override
  String? get photoURL => null;
}

void main() {
  group('TS-01 — TC-03 | Session Persistence', () {
    test('authStateProvider emits user when stream fires', () async {
      final mockUser = _MockUser();
      final controller = StreamController<User?>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      // Listen to start the provider
      final sub = container.listen(authStateProvider, (_, __) {});

      controller.add(mockUser);
      await Future.delayed(Duration.zero);

      final state = container.read(authStateProvider);
      expect(
        state,
        isA<AsyncData<User?>>(),
        reason: 'TC-03: Auth state must reflect persisted session',
      );
      expect(state.value, equals(mockUser));
      sub.close();
    });

    test('currentUserProvider returns user synchronously after stream emits', () async {
      final mockUser = _MockUser();
      final controller = StreamController<User?>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(authStateProvider, (_, __) {});

      controller.add(mockUser);
      await Future.delayed(Duration.zero);

      final current = container.read(currentUserProvider);
      expect(current, equals(mockUser));
      sub.close();
    });

    test('authStateProvider emits null on sign-out (TC-04)', () async {
      final mockUser = _MockUser();
      final controller = StreamController<User?>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(authStateProvider, (_, __) {});

      // Sign in
      controller.add(mockUser);
      await Future.delayed(Duration.zero);
      expect(container.read(authStateProvider).value, equals(mockUser));

      // Sign out
      controller.add(null);
      await Future.delayed(Duration.zero);

      expect(
        container.read(authStateProvider).value,
        isNull,
        reason: 'TC-04: After sign-out, auth state must be null',
      );
      sub.close();
    });

    test('authLoadingProvider is true while stream has no data yet', () async {
      final controller = StreamController<User?>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(authStateProvider, (_, __) {});

      expect(container.read(authLoadingProvider), isTrue);
      sub.close();
    });
  });
}
