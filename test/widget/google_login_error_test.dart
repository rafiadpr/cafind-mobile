import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:cafind/presentation/screens/auth/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Future<UserCredential?> Function() action,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [googleSignInActionProvider.overrideWithValue(action)],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk dengan Google'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Google configuration error appears and login buttons are reenabled',
    (tester) async {
      const message =
          'Login Google belum dapat digunakan di versi aplikasi ini. Kamu bisa masuk sebagai tamu.';
      await open(
        tester,
        () async =>
            throw const AuthException('google-configuration-error', message),
      );
      expect(find.text(message), findsOneWidget);
      final buttons = tester.widgetList<OutlinedButton>(
        find.byType(OutlinedButton),
      );
      expect(buttons.every((button) => button.onPressed != null), isTrue);
    },
  );

  testWidgets('canceling Google sign-in shows no failure banner', (
    tester,
  ) async {
    await open(tester, () async => null);
    expect(find.textContaining('gagal'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
