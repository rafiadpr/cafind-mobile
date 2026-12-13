import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/screens/onboarding/onboarding_screen.dart';

Widget _testApp() => ProviderScope(
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const OnboardingScreen(),
      ),
    );

void main() {
  group('OnboardingScreen Widget Tests', () {
    testWidgets('onboarding remains scrollable on a 320 × 640 screen', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_testApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Lewati'), findsWidgets);
      final slide = find.byType(SingleChildScrollView).first;
      await tester.drag(slide, const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders PageView with slide 1 content and "Lewati" button', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      // PageView is present
      expect(find.byType(PageView), findsOneWidget);

      // Slide 1 title is rendered in Indonesian
      expect(find.text('Temukan Cafe Terbaik di Malang'), findsOneWidget);

      // "Lewati" skip button is rendered
      expect(find.text('Lewati'), findsWidgets);

      // "Lanjut" next button is rendered
      expect(find.text('Lanjut'), findsOneWidget);
    });

    testWidgets('tapping "Lanjut" navigates to slide 2', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      // Tap "Lanjut"
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      // Slide 2 title is rendered
      expect(find.text('Rekomendasi Cerdas Sesuai Vibe'), findsOneWidget);
    });

    testWidgets('swiping to the last slide renders "Mulai Sekarang" button', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      // Drag to slide 2
      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Drag to slide 3
      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Slide 3 title is rendered
      expect(find.text('Eksplorasi Peta Interaktif'), findsOneWidget);

      // "Mulai Sekarang" button is rendered on the last slide
      expect(find.text('Mulai Sekarang'), findsOneWidget);
    });
  });
}
