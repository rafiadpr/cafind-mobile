import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/data/repositories/search_history_repository.dart';
import 'package:cafind/domain/entities/search_history_entry.dart';
import 'package:cafind/domain/repositories/cafe_repository.dart';
import 'package:cafind/domain/usecases/cafe_usecases.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:cafind/presentation/providers/search_history_provider.dart';
import 'package:cafind/presentation/providers/search_provider.dart';
import 'package:cafind/presentation/screens/profile/profile_screen.dart';
import 'package:cafind/presentation/screens/profile/search_history_screen.dart';
import 'package:cafind/presentation/screens/search/search_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/search_history_fakes.dart';

class _Cafes extends Mock implements CafeRepository {}

void main() {
  late SearchHistoryRepository history;
  late _Cafes cafes;

  setUp(() {
    history = SearchHistoryRepository(MemoryHistoryPreferences());
    cafes = _Cafes();
    when(() => cafes.semanticSearch(any())).thenAnswer((_) async => []);
    when(() => cafes.getRecommendations(any())).thenAnswer((_) async => []);
  });

  Future<GoRouter> open(
    WidgetTester tester, {
    User? user,
    String location = '/profile/history',
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
        GoRoute(
          path: '/profile/history',
          builder: (_, _) => const SearchHistoryScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (_, state) => SearchScreen(
            initialQuery: state.uri.queryParameters['query'],
            initialAspects: state.uri.queryParametersAll['aspect'] ?? const [],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.value(user)),
          searchHistoryRepositoryProvider.overrideWithValue(history),
          searchCafesUseCaseProvider.overrideWithValue(
            SearchCafesUseCase(cafes),
          ),
          getRecommendationsUseCaseProvider.overrideWithValue(
            GetRecommendationsUseCase(cafes),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('anonymous guest tapping history gets login alert', (
    tester,
  ) async {
    final router = await open(
      tester,
      user: historyTestUser(uid: 'anonymous-test-user-123456', guest: true),
      location: '/profile',
    );
    await tester.tap(find.text('Riwayat Pencarian'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('silahkan login terlebih dahulu'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/profile');
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('logged-out user cannot access history through a direct route', (
    tester,
  ) async {
    await history.add(
      'google-a',
      SearchHistoryEntry(query: 'private query', searchedAt: DateTime.now()),
    );
    await open(tester);
    expect(find.text('silahkan login terlebih dahulu'), findsOneWidget);
    expect(find.text('private query'), findsNothing);
  });

  testWidgets(
    'Google user opens history from profile and replays encoded query',
    (tester) async {
      const query = 'wifi cepat & kopi ☕';
      await history.add(
        'google-a',
        SearchHistoryEntry(query: query, searchedAt: DateTime.now()),
      );
      final router = await open(
        tester,
        user: historyTestUser(),
        location: '/profile',
      );
      await tester.tap(find.text('Riwayat Pencarian'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchHistoryScreen), findsOneWidget);
      expect(find.text(query), findsOneWidget);
      await tester.tap(find.text(query));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        query,
      );
      expect(
        router.routeInformationProvider.value.uri.queryParameters['query'],
        query,
      );
      verify(() => cafes.semanticSearch(query)).called(1);
    },
  );

  testWidgets(
    'ABSA history restores selected filters and runs recommendations',
    (tester) async {
      final entry = SearchHistoryEntry(
        query: 'wifi cepat, kopi enak',
        aspects: ['wifi cepat', 'kopi enak'],
        searchedAt: DateTime.now(),
      );
      await history.add('google-a', entry);
      await open(tester, user: historyTestUser());
      await tester.tap(find.text(entry.query));
      await tester.pumpAndSettle();
      verify(() => cafes.getRecommendations(['wifi cepat', 'kopi enak']))
          .called(1);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'wifi cepat'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'kopi enak'))
            .selected,
        isTrue,
      );
    },
  );

  testWidgets('single deletion and confirmed clear update persistent history', (
    tester,
  ) async {
    await history.add(
      'google-a',
      SearchHistoryEntry(query: 'wifi cepat', searchedAt: DateTime.now()),
    );
    await history.add(
      'google-a',
      SearchHistoryEntry(query: 'kopi enak', searchedAt: DateTime.now()),
    );
    await open(tester, user: historyTestUser());
    await tester.tap(find.byTooltip('Hapus pencarian').first);
    await tester.pumpAndSettle();
    expect(await history.load('google-a'), hasLength(1));
    await tester.tap(find.text('Hapus semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await history.load('google-a'), hasLength(1));
    await tester.tap(find.text('Hapus semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus riwayat'));
    await tester.pumpAndSettle();
    expect(await history.load('google-a'), isEmpty);
    expect(find.text('Belum ada riwayat pencarian'), findsOneWidget);
  });
}
