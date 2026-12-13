// TC-06, TC-08, TC-09 — Search Screen widget tests
// Verifies UI responses for empty query, emoji queries, and search results.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/screens/search/search_screen.dart';
import 'package:cafind/presentation/providers/search_provider.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';

Widget _testApp({List<dynamic> overrides = const []}) => ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const SearchScreen(),
      ),
    );

void main() {
  group('TS-02 — Search Screen', () {
    testWidgets('ABSA Filter scrolls from criteria to results on a short screen', (tester) async {
      tester.view.physicalSize = const Size(320, 430);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_testApp(overrides: [
        recommendationResultsProvider.overrideWith(() => _EvidenceRecommendations()),
      ]));
      await tester.tap(find.text('ABSA Filter'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final tab = find.byKey(const ValueKey('absa-filter-scroll'));
      final scrollable = find.descendant(of: tab, matching: find.byType(Scrollable));
      await tester.scrollUntilVisible(find.text('Cafe Uji'), 130, scrollable: scrollable);
      expect(find.text('Cafe Uji'), findsOneWidget);
    });

    testWidgets('ABSA Filter shows partial criteria and dated review evidence', (tester) async {
      await tester.pumpWidget(_testApp(overrides: [
        recommendationResultsProvider.overrideWith(() => _EvidenceRecommendations()),
      ]));
      await tester.tap(find.text('ABSA Filter'));
      await tester.pumpAndSettle();

      expect(find.text('Cocok sebagian'), findsOneWidget);
      expect(find.text('harga murah · 11/10/2026'), findsOneWidget);
      expect(find.text('“Harganya terjangkau”'), findsOneWidget);
    });
    testWidgets('TC-06: Search tabs are rendered', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.text('Semantic Search'), findsOneWidget);
      expect(find.text('ABSA Filter'), findsOneWidget);
    });

    testWidgets('TC-06: Search text field is present', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('TC-08: Submitting empty query shows "Masukkan kriteria pencarian" snackbar',
        (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      // Find the TextField and submit with empty text
      final textField = find.byType(TextField);
      await tester.tap(textField);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(
        find.text('Masukkan kriteria pencarian'),
        findsOneWidget,
        reason:
            'TC-08: Empty search must show validation snackbar in Indonesian',
      );
      
      // Allow snackbar timer to expire to prevent "A Timer is still pending" error
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('TC-09: A failed query can be retried and has its own message',
        (tester) async {
      await tester.pumpWidget(
        _testApp(
          overrides: [
            searchResultsProvider.overrideWith(() => _ErrorSearchNotifier()),
          ],
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'wifi cepat');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(
        find.text('Gagal memuat hasil pencarian.'),
        findsOneWidget,
      );
      expect(find.text('Tidak ada rekomendasi yang sesuai'), findsNothing);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();

      expect(find.text('Tidak ada rekomendasi yang sesuai'), findsOneWidget);
      expect(find.text('Gagal memuat hasil pencarian.'), findsNothing);
    });

    testWidgets('TC-06: Loading state shows spinner', (tester) async {
      await tester.pumpWidget(
        _testApp(
          overrides: [
            searchResultsProvider.overrideWith(() => _LoadingSearchNotifier()),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('TC-06: Results list is rendered when data is available',
        (tester) async {
      await tester.pumpWidget(
        _testApp(
          overrides: [
            searchResultsProvider
                .overrideWith(() => _DataSearchNotifier()),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Cafe Test 1'), findsOneWidget);
    });

    testWidgets('semantic search shows review evidence and labels popular suggestions', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_testApp(overrides: [
        searchResultsProvider.overrideWith(() => _DataSearchNotifier([
          CafeEntity(
            id: 'partial', name: 'Kafe Teduh', address: 'Jl. Malang',
            latitude: -7.8, longitude: 110.3, rating: 4.5, reviewCount: 20,
            absa: const [AspectSentiment(aspect: 'price', sentiment: 'positive', confidence: 0.99)],
            searchMatch: CafeSearchMatch.partial, reviewExcerpt: 'Suasana tenang',
            reviewPublishedAt: DateTime(2026, 10, 11),
          ),
          const CafeEntity(
            id: 'popular', name: 'Kafe Ramai', address: 'Jl. Malang',
            latitude: -7.8, longitude: 110.3, rating: 5, reviewCount: 50,
            searchMatch: CafeSearchMatch.popular,
          ),
        ])),
      ]));
      await tester.pumpAndSettle();

      expect(find.text('Cocok sebagian'), findsOneWidget);
      expect(find.text('“Suasana tenang”'), findsOneWidget);
      expect(find.text('11/10/2026'), findsOneWidget);
      expect(find.text('Kafe populer'), findsOneWidget);
      expect(find.text('Kafe Ramai'), findsOneWidget);
      expect(find.text('✓ price'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}

class _EvidenceRecommendations extends RecommendationNotifier {
  @override
  Future<List<CafeEntity>> build() async => [
    CafeEntity(
      id: 'filter-test', name: 'Cafe Uji', address: 'Jl. Malang',
      latitude: -7.8, longitude: 110.3, rating: 4.5, reviewCount: 20,
      matchesAllCriteria: false,
      criterionEvidence: [
        CafeCriterionEvidence('harga murah', 'Harganya terjangkau', DateTime(2026, 10, 11)),
      ],
    ),
  ];
}

// ─── Test notifiers ────────────────────────────────────────────────────────────

class _ErrorSearchNotifier extends AsyncNotifier<List<CafeEntity>>
    implements SearchNotifier {
  bool _failedOnce = false;

  @override
  Future<List<CafeEntity>> build() async => [];

  @override
  Future<void> search(String query) async {
    ref.read(searchQueryProvider.notifier).set(query);
    state = _failedOnce
        ? const AsyncData([])
        : AsyncError(Exception('HTTP 500 server error'), StackTrace.current);
    _failedOnce = true;
  }

  @override
  void clear() {}
}

class _LoadingSearchNotifier extends AsyncNotifier<List<CafeEntity>>
    implements SearchNotifier {
  @override
  Future<List<CafeEntity>> build() async {
    // Never complete, without registering a Timer
    return Completer<List<CafeEntity>>().future;
  }

  @override
  Future<void> search(String query) async {}

  @override
  void clear() {}
}

class _DataSearchNotifier extends AsyncNotifier<List<CafeEntity>>
    implements SearchNotifier {
  _DataSearchNotifier([this.cafes = const [
    CafeEntity(
      id: 'test-001',
      name: 'Cafe Test 1',
      address: 'Jl. Test',
      latitude: -7.8,
      longitude: 110.3,
      rating: 4.5,
      reviewCount: 20,
    ),
  ]]);

  final List<CafeEntity> cafes;

  @override
  Future<List<CafeEntity>> build() async => cafes;

  @override
  Future<void> search(String query) async {}

  @override
  void clear() {}
}
