/// Cafind — Language Provider
/// ===========================
/// Manages language state (Indonesian default vs English).
/// Exposes reactive strings to the entire application.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_strings.dart';

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.id; // Indonesian is default

  void setLanguage(AppLanguage language) {
    if (state != language) {
      state = language;
    }
  }

  void toggle() {
    state = state == AppLanguage.id ? AppLanguage.en : AppLanguage.id;
  }

  //   void setLanguage(AppLanguage language) {
  //   state = AppLanguage.id;
  // }
}

/// Provides current active language
final languageProvider =
    NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);

/// Provides localized strings reactive to current language
final stringsProvider = Provider<AppStrings>((ref) {
  final currentLang = ref.watch(languageProvider);
  return currentLang == AppLanguage.en ? AppStrings.en : AppStrings.id;
});
