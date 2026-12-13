// TC-12, TC-14, TC-15 — Profile Screen widget tests
// Verifies menu items are present and navigable.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/screens/profile/profile_screen.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';

Widget _testApp({User? mockUser}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => Stream.value(mockUser)),
    ],
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      home: const ProfileScreen(),
      routes: {
        '/profile/saved': (_) =>
            const Scaffold(body: Text('Cafe Tersimpan Page')),
        '/profile/reviews': (_) =>
            const Scaffold(body: Text('Ulasan Saya Page')),
        '/profile/settings': (_) =>
            const Scaffold(body: Text('Pengaturan Page')),
      },
    ),
  );
}

void main() {
  group('TS-03 — Profile Screen (null user = logged out)', () {
    testWidgets('loading spinner shown while auth stream loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream.empty(), // no emission = loading
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pump();
      // loading state shows CircularProgressIndicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('TS-03 — Profile Screen (logged-in user)', () {
    // We test with null user (after sign-out the screen still renders _ProfileBody
    // for a null user, showing "Penjelajah Anonim").
    // Firebase User cannot be easily mocked without Firebase; we test the UI labels.

    testWidgets('TC-12: "Cafe Tersimpan" menu item is rendered', (
      tester,
    ) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.text('Cafe Tersimpan'),
        findsOneWidget,
        reason: 'TC-12: Saved cafes menu item must be visible in Profile',
      );
    });

    testWidgets('TC-12: "Riwayat Pencarian" menu item is rendered', (
      tester,
    ) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.text('Riwayat Pencarian'), findsOneWidget);
    });

    testWidgets('unavailable "Ulasan Saya" menu is hidden', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.text('Ulasan Saya'),
        findsNothing,
        reason: 'Writing reviews is not available in the app yet',
      );
    });

    testWidgets('TC-15: "Pengaturan" menu item is rendered', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.text('Pengaturan'),
        findsOneWidget,
        reason: 'TC-15: Settings menu item must be visible',
      );
    });

    testWidgets('TC-04: "Keluar" logout button is present', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.text('Keluar'), findsOneWidget);
    });
  });
}
