// TC-01, TC-02 — Login Screen widget tests
// Verifies the login screen renders the expected buttons.
// Note: Actual Firebase OAuth calls are not executed in widget tests.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/screens/auth/login_screen.dart';

Widget _testApp(Widget child) => ProviderScope(
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: child,
      ),
    );

void main() {
  group('TS-01 — TC-01, TC-02 | Login Screen', () {
    testWidgets('TC-01: "Masuk dengan Google" button is present', (tester) async {
      await tester.pumpWidget(_testApp(const LoginScreen()));
      await tester.pump();

      expect(
        find.text('Masuk dengan Google'),
        findsOneWidget,
        reason: 'TC-01: Google sign-in button must be visible on the login screen',
      );
    });

    testWidgets('TC-02: "Jelajahi Tanpa Akun" button is present', (tester) async {
      await tester.pumpWidget(_testApp(const LoginScreen()));
      await tester.pump();

      expect(
        find.text('Jelajahi Tanpa Akun'),
        findsOneWidget,
        reason: 'TC-02: Guest login button must be visible',
      );
    });

    testWidgets('app logo icon is rendered', (tester) async {
      await tester.pumpWidget(_testApp(const LoginScreen()));
      await tester.pump();

      expect(find.byIcon(Icons.local_cafe_rounded), findsWidgets);
    });

    testWidgets('CafInd brand text is rendered', (tester) async {
      await tester.pumpWidget(_testApp(const LoginScreen()));
      await tester.pump();

      // RichText contains 'Caf' and 'ind' as separate spans
      expect(find.textContaining('Caf'), findsWidgets);
    });

    testWidgets('both auth buttons are rendered as OutlinedButton', (tester) async {
      await tester.pumpWidget(_testApp(const LoginScreen()));
      await tester.pump();

      expect(find.byType(OutlinedButton), findsNWidgets(2));
    });
  });
}
