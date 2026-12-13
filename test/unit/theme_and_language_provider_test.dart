import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/core/localization/app_strings.dart';
import 'package:cafind/presentation/providers/language_provider.dart';
import 'package:cafind/presentation/providers/theme_provider.dart';

void main() {
  group('ThemeModeProvider Tests', () {
    test('defaults to ThemeMode.dark', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mode = container.read(themeModeProvider);
      expect(mode, equals(ThemeMode.dark));
      expect(container.read(isDarkModeProvider), isTrue);
    });

    test('toggleTheme switches between dark and light', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeModeProvider.notifier);
      expect(container.read(themeModeProvider), equals(ThemeMode.dark));

      notifier.toggleTheme();
      expect(container.read(themeModeProvider), equals(ThemeMode.light));
      expect(container.read(isDarkModeProvider), isFalse);

      notifier.toggleTheme();
      expect(container.read(themeModeProvider), equals(ThemeMode.dark));
      expect(container.read(isDarkModeProvider), isTrue);
    });

    test('setThemeMode directly sets mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeModeProvider.notifier);
      notifier.setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), equals(ThemeMode.light));
    });
  });

  group('LanguageProvider & StringsProvider Tests', () {
    test('defaults to AppLanguage.id and provides Indonesian strings', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final lang = container.read(languageProvider);
      final strings = container.read(stringsProvider);

      expect(lang, equals(AppLanguage.id));
      expect(strings.language, equals(AppLanguage.id));
      expect(strings.settingsTitle, equals('Pengaturan'));
      expect(strings.skip, equals('Lewati'));
      expect(strings.getStarted, equals('Mulai Sekarang'));
    });

    test('switching to AppLanguage.en dynamically updates strings to English', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(languageProvider.notifier);
      notifier.setLanguage(AppLanguage.en);

      final lang = container.read(languageProvider);
      final strings = container.read(stringsProvider);

      expect(lang, equals(AppLanguage.en));
      expect(strings.language, equals(AppLanguage.en));
      expect(strings.settingsTitle, equals('Settings'));
      expect(strings.skip, equals('Skip'));
      expect(strings.getStarted, equals('Get Started'));
    });

    test('toggle switches between id and en', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(languageProvider.notifier);
      notifier.toggle();
      expect(container.read(languageProvider), equals(AppLanguage.en));

      notifier.toggle();
      expect(container.read(languageProvider), equals(AppLanguage.id));
    });
  });
}
