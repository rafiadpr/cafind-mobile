// TC-13 — Home Screen widget tests
// Verifies cafe cards show their available ABSA results.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/screens/home/home_screen.dart';
import 'package:cafind/presentation/widgets/review_chip.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';

import 'package:cafind/presentation/providers/cafe_provider.dart';

// Minimal test data
const _testCafe = CafeEntity(
  id: 'test-001',
  name: 'Test Cafe',
  address: 'Jl. Test No.1, Malang',
  latitude: -7.98,
  longitude: 112.63,
  rating: 4.5,
  reviewCount: 100,
  categories: ['WFC', 'Quiet'],
  absa: [
    AspectSentiment(aspect: 'price', sentiment: 'positive', confidence: 0.93),
    AspectSentiment(aspect: 'taste', sentiment: 'positive', confidence: 0.90),
    AspectSentiment(aspect: 'service', sentiment: 'positive', confidence: 0.75),
    AspectSentiment(
      aspect: 'ambience',
      sentiment: 'positive',
      confidence: 0.88,
    ),
    AspectSentiment(aspect: 'wifi', sentiment: 'negative', confidence: 0.91),
    AspectSentiment(aspect: 'facility', sentiment: 'neutral', confidence: 0.83),
    AspectSentiment(
      aspect: 'food_beverage',
      sentiment: 'positive',
      confidence: 0.89,
    ),
  ],
);

class _FakeCafeListNotifier extends CafeListNotifier {
  final List<CafeEntity> dummyCafes;
  bool refreshCalled = false;
  _FakeCafeListNotifier(this.dummyCafes);

  @override
  Future<List<CafeEntity>> build() async => dummyCafes;

  @override
  Future<void> refresh({bool shuffle = false}) async {
    refreshCalled = true;
  }

  @override
  Future<void> refreshRandomFeed() async {
    refreshCalled = true;
  }
}

Widget _testApp(List<CafeEntity> cafes) => ProviderScope(
      overrides: [
        cafeListProvider.overrideWith(() => _FakeCafeListNotifier(cafes)),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );

void main() {
  group('TS-03 — TC-13 | Home Screen Indicators', () {
    testWidgets('cafe card shows "Rekomendasi Untukmu" section', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(find.text('Rekomendasi Untukmu'), findsOneWidget);
    });

    testWidgets('cafe card renders cafe name', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(find.text('Test Cafe'), findsOneWidget);
    });

    testWidgets('TC-13: Price indicator label is shown', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(
        find.text('Harga'),
        findsWidgets,
        reason: 'TC-13: Price indicator must appear on cafe card',
      );
    });

    testWidgets('TC-13: Taste indicator label is shown', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(
        find.text('Rasa'),
        findsWidgets,
        reason: 'TC-13: Taste indicator must appear on cafe card',
      );
    });

    testWidgets('TC-13: Service indicator label is shown', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(
        find.text('Pelayanan'),
        findsWidgets,
        reason: 'TC-13: Service indicator must appear on cafe card',
      );
    });

    testWidgets('TC-13: all ABSA aspects and confidence scores are shown', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(tester.takeException(), isNull);
      final aspects = tester.widgetList<ReviewChip>(find.byType(ReviewChip));
      expect(aspects.map((chip) => chip.aspect), orderedEquals(_testCafe.absa));
      expect(aspects.every((chip) => chip.compact), isTrue);
      expect(
        find.text('Analisis Sentimen · Skor sentimen'),
        findsOneWidget,
      );
      expect(find.text('93%'), findsOneWidget);
      expect(find.text('Suasana'), findsOneWidget);
      expect(find.text('WiFi'), findsOneWidget);
      expect(find.text('91%'), findsOneWidget);
      expect(find.text('✗'), findsOneWidget);
      expect(find.text('Fasilitas'), findsOneWidget);
      expect(find.text('83%'), findsOneWidget);
      expect(find.text('~'), findsOneWidget);
      expect(find.text('Makanan dan minuman'), findsOneWidget);
    });

    testWidgets('TC-11: Bookmark icon button is present on cafe card', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      // Bookmark button (filled or border) should exist
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Icon &&
              (w.icon == Icons.bookmark_rounded ||
                  w.icon == Icons.bookmark_border_rounded),
        ),
        findsWidgets,
        reason: 'TC-11: Bookmark button must be visible on home cafe cards',
      );
    });

    testWidgets('TC-11: tapping bookmark icon toggles saved state', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      // Find the unfilled bookmark and tap it
      final bookmarkFinder = find.byIcon(Icons.bookmark_border_rounded);
      expect(bookmarkFinder, findsOneWidget);
      await tester.tap(bookmarkFinder);
      await tester.pump();

      // After tap: should show filled bookmark
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });

    testWidgets('RefreshIndicator is present and wraps the view', (tester) async {
      await tester.pumpWidget(_testApp([_testCafe]));
      await tester.pump();

      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('Refresh IconButton is present in header and invokes refresh', (tester) async {
      final notifier = _FakeCafeListNotifier([_testCafe]);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          cafeListProvider.overrideWith(() => notifier),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const HomeScreen(),
        ),
      ));
      await tester.pump();

      final refreshButton = find.widgetWithIcon(IconButton, Icons.refresh);
      expect(refreshButton, findsOneWidget);

      await tester.tap(refreshButton);
      await tester.pump();

      expect(notifier.refreshCalled, isTrue);
    });
  });
}

