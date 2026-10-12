import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final language = ref.watch(languageProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        children: [
          SwitchListTile.adaptive(
            title: Text(strings.darkMode),
            value: isDark,
            onChanged: (enabled) => ref
                .read(themeModeProvider.notifier)
                .setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light),
          ),
          ListTile(
            title: Text(strings.languageSelection),
            trailing: DropdownButton<AppLanguage>(
              value: language,
              items: AppLanguage.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.displayName),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  ref.read(languageProvider.notifier).setLanguage(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
