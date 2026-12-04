// TC-16 — Cafe Detail Screen widget tests
// Verifies detail screen displays address, rating, and ABSA indicators.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/core/localization/app_strings.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/providers/language_provider.dart';
import 'package:cafind/presentation/screens/detail/cafe_detail_screen.dart';
import 'package:cafind/presentation/widgets/star_rating.dart';

final _testCafe = CafeEntity(
  id: 'cafe-detail-test',
  name: 'Space Roastery',
  address: 'Jl. Cendrawasih No.25, Condongcatur, Sleman',
  latitude: -7.750,
  longitude: 110.380,
  rating: 4.7,
  reviewCount: 128,
  categories: ['WFC', 'Specialty Coffee'],
  absa: [
    const AspectSentiment(aspect: 'wifi', sentiment: 'positive', confidence: 0.95),
    const AspectSentiment(aspect: 'price', sentiment: 'neutral', confidence: 0.72),
    const AspectSentiment(
      aspect: 'ambience',
      sentiment: 'positive',
      confidence: 0.91,
    ),
    const AspectSentiment(
      aspect: 'food_beverage',
      sentiment: 'positive',
      confidence: 0.89,
    ),
  ],
);

Widget _testApp() => ProviderScope(
      overrides: [
        cafeDetailProvider('cafe-detail-test').overrideWith(
          () => _TestCafeDetailNotifier(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const CafeDetailScreen(cafeId: 'cafe-detail-test'),
      ),
    );

void main() {
  group('TS-04 — TC-16 | Cafe Detail Screen', () {
    testWidgets('cafe name is displayed', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(
        find.text('Space Roastery'),
        findsOneWidget,
        reason: 'TC-16: Cafe name must be visible in detail page',
      );
    });

    testWidgets('cafe address is displayed', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Cendrawasih'),
        findsWidgets,
        reason: 'TC-16: Address must be visible in detail page',
      );
    });

    testWidgets('star rating widget is displayed', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(
        find.byType(StarRating),
        findsOneWidget,
        reason: 'TC-16: Rating indicator must be shown',
      );
    });

    testWidgets('review count is displayed', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(find.textContaining('128'), findsWidgets);
    });

    testWidgets('missing price is shown as unavailable', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(find.text('Harga belum tersedia'), findsOneWidget);
    });

    testWidgets('ABSA sentiment section is rendered', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.id.sentimentAnalysis),
        findsOneWidget,
        reason: 'TC-16: ABSA indicators must appear in the detail page',
      );
    });

    testWidgets('WFC category chip is displayed', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(
        find.text('WFC'),
        findsWidgets,
        reason: 'TC-16: WFC indicator must be visible in detail page',
      );
    });

    testWidgets('ABSA follows the app language', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.id.sentimentAnalysisDescription), findsOneWidget);
      expect(find.text('WiFi'), findsOneWidget);
      expect(find.text('Harga'), findsOneWidget);
      expect(find.text('Suasana'), findsOneWidget);
      expect(find.text('Makanan dan minuman'), findsOneWidget);
      expect(find.text('89%'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(CafeDetailScreen)),
        listen: false,
      );
      container.read(languageProvider.notifier).setLanguage(AppLanguage.en);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.en.sentimentAnalysis), findsOneWidget);
      expect(find.text(AppStrings.en.sentimentAnalysisDescription), findsOneWidget);
      expect(find.text('Price'), findsOneWidget);
      expect(find.text('Ambience'), findsOneWidget);
      expect(find.text('Food and drinks'), findsOneWidget);
      expect(find.text('89%'), findsOneWidget);
    });
  });
}

// ─── Test notifier ─────────────────────────────────────────────────────────────

class _TestCafeDetailNotifier extends CafeDetailNotifier {
  _TestCafeDetailNotifier() : super('cafe-detail-test');

  @override
  Future<CafeEntity> build() async => _testCafe;
}
