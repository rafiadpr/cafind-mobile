import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/core/localization/app_strings.dart';
import 'package:cafind/presentation/providers/cafe_notifications_provider.dart';
import 'package:cafind/presentation/providers/language_provider.dart';
import 'package:cafind/presentation/providers/theme_provider.dart';
import 'package:cafind/presentation/screens/profile/settings_screen.dart';

Widget _testApp({ProviderContainer? container}) {
  return UncontrolledProviderScope(
    container: container ?? _testContainer(),
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SettingsScreen(),
    ),
  );
}

ProviderContainer _testContainer() => ProviderContainer(
  overrides: [
    cafeNotificationsProvider.overrideWith(_TestCafeNotifications.new),
  ],
);

class _TestCafeNotifications extends CafeNotifications {
  @override
  Future<bool> build() async => false;

  @override
  Future<CafeNotificationResult?> setEnabled(bool enabled) async {
    state = AsyncData(enabled);
    return enabled ? CafeNotificationResult.scheduled : null;
  }

  @override
  Future<CafeNotificationResult?> showDemoNotification() async =>
      CafeNotificationResult.sent;
}

void main() {
  group('SettingsScreen Widget Tests', () {
    testWidgets('renders appearance and language sections', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);
      expect(find.text('Pilihan Bahasa'), findsOneWidget);
      expect(find.text('Rekomendasi kafe'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Versi Aplikasi'), 150);
      expect(find.text('Versi Aplikasi'), findsOneWidget);
    });

    testWidgets('toggling theme switch changes ThemeMode state', (
      tester,
    ) async {
      final container = _testContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_testApp(container: container));
      await tester.pump();

      // Initially dark
      expect(container.read(themeModeProvider), equals(ThemeMode.dark));

      // Tap Switch
      final switchFinder = find.byKey(const Key('dark_mode_switch'));
      expect(switchFinder, findsOneWidget);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // State toggled to light
      expect(container.read(themeModeProvider), equals(ThemeMode.light));
    });

    testWidgets('language selection is disabled and keeps Indonesian', (
      tester,
    ) async {
      final container = _testContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(_testApp(container: container));
      await tester.pump();

      // Tap language tile
      await tester.tap(find.text('Pilihan Bahasa'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Bahasa Indonesia'), findsOneWidget);
      expect(find.text('English'), findsNothing);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(container.read(languageProvider), equals(AppLanguage.id));
      expect(find.text('Pengaturan'), findsOneWidget);
    });

    testWidgets('enables and disables café recommendations', (tester) async {
      final container = _testContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(_testApp(container: container));
      await tester.pumpAndSettle();

      final toggle = find.byKey(const Key('cafe_notifications_switch'));
      await tester.ensureVisible(toggle);
      await tester.tap(
        find.descendant(of: toggle, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();
      expect(container.read(cafeNotificationsProvider).value, isTrue);
      expect(
        find.text('Notifikasi dijadwalkan sekitar tengah hari.'),
        findsOneWidget,
      );

      final demo = find.text('Kirim notifikasi sekarang');
      await tester.ensureVisible(demo);
      await tester.tap(demo);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Notifikasi terkirim. Buka panel notifikasi untuk melihatnya.',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: toggle, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();
      expect(container.read(cafeNotificationsProvider).value, isFalse);
    });
  });
}
