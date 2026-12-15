import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../providers/cafe_notifications_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';

/// Cafind — Settings Screen
/// ========================
/// Allows users to:
/// 1. Toggle between Dark Mode and Light Mode on the fly.
/// 2. View app version and AI model specifications.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final currentLang = ref.watch(languageProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(strings.settingsTitle),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // ─── Tampilan / Appearance ─────────────────────────────────────────
          _SettingsSection(
            title: strings.sectionAppearance,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.darkMode,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.darkModeDesc,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textHintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      key: const Key('dark_mode_switch'),
                      value: isDark,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(
                              val ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (CafeNotifications.isSupported) ...[
            _SettingsSection(
              title: currentLang == AppLanguage.en
                  ? 'Notifications'
                  : 'Notifikasi',
              children: [
                const Material(
                  type: MaterialType.transparency,
                  child: _CafeNotificationsTile(),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // ─── Tentang / About ───────────────────────────────────────────────
          _SettingsSection(
            title: strings.sectionAbout,
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: strings.appVersion,
                trailing: Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: context.textHintColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Divider(height: 1, color: context.borderColor, indent: 56),
              _SettingsTile(
                icon: Icons.local_cafe_rounded,
                title: strings.aboutApp,
                subtitle: strings.aboutAppDesc,
              ),
              Divider(height: 1, color: context.borderColor, indent: 56),
              _SettingsTile(
                icon: Icons.psychology_rounded,
                title: strings.aiTechnology,
                subtitle: strings.aiTechnologyDesc,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CafeNotificationsTile extends ConsumerStatefulWidget {
  const _CafeNotificationsTile();

  @override
  ConsumerState<_CafeNotificationsTile> createState() =>
      _CafeNotificationsTileState();
}

class _CafeNotificationsTileState
    extends ConsumerState<_CafeNotificationsTile> {
  bool _sendingDemo = false;

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(cafeNotificationsProvider);
    final english = ref.watch(languageProvider) == AppLanguage.en;
    return Column(
      children: [
        SwitchListTile.adaptive(
          key: const Key('cafe_notifications_switch'),
          secondary: const Icon(
            Icons.notifications_outlined,
            color: AppColors.primary,
          ),
          title: Text(english ? 'Café recommendations' : 'Rekomendasi kafe'),
          subtitle: Text(
            english
                ? 'Up to one alert a day based on your location when you open Cafind.'
                : 'Maksimal satu notifikasi sehari, sesuai lokasi saat kamu membuka Cafind.',
          ),
          value: enabled.value ?? false,
          onChanged: enabled.isLoading || _sendingDemo
              ? null
              : (value) => _run(
                  ref
                      .read(cafeNotificationsProvider.notifier)
                      .setEnabled(value),
                  english: english,
                ),
        ),
        if (kDebugMode && enabled.value == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: _sendingDemo
                    ? null
                    : () async {
                        setState(() => _sendingDemo = true);
                        await _run(
                          ref
                              .read(cafeNotificationsProvider.notifier)
                              .showDemoNotification(),
                          english: english,
                        );
                        if (mounted) setState(() => _sendingDemo = false);
                      },
                child: Text(
                  english
                      ? 'Send notification now'
                      : 'Kirim notifikasi sekarang',
                ),
              ),
            ),
          ),
        if (kDebugMode && defaultTargetPlatform == TargetPlatform.android)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: OutlinedButton(
                onPressed: () => _copyDemoToken(english),
                child: Text(english ? 'Copy FCM token' : 'Salin token FCM'),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _copyDemoToken(bool english) async {
    String? token;
    try {
      token = await ref
          .read(cafeNotificationsProvider.notifier)
          .getDemoFcmToken();
      if (token != null) await Clipboard.setData(ClipboardData(text: token));
    } catch (_) {
      token = null;
    }
    if (!mounted) return;
    final message = token == null
        ? (english
              ? 'Could not get the device token. Check notifications and your connection.'
              : 'Token belum tersedia. Periksa izin notifikasi dan koneksi internet.')
        : (english ? 'FCM token copied.' : 'Token FCM disalin.');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(
    Future<CafeNotificationResult?> action, {
    required bool english,
  }) async {
    String? message;
    try {
      message = switch (await action) {
        CafeNotificationResult.locationUnavailable =>
          english
              ? 'Turn on location and allow Cafind to use it in your phone settings.'
              : 'Nyalakan lokasi dan izinkan Cafind mengaksesnya lewat pengaturan ponsel.',
        CafeNotificationResult.permissionDenied =>
          english
              ? 'Allow Cafind notifications in your phone settings.'
              : 'Izinkan notifikasi Cafind lewat pengaturan ponsel.',
        CafeNotificationResult.noCafe =>
          english
              ? 'No café found within 5 km. Cafind will check again when you reopen it.'
              : 'Belum ada kafe dalam radius 5 km. Cafind akan cek lagi saat dibuka.',
        CafeNotificationResult.scheduled =>
          english
              ? 'The recommendation is scheduled for around noon.'
              : 'Notifikasi dijadwalkan sekitar tengah hari.',
        CafeNotificationResult.sent =>
          english
              ? 'Notification sent. Open the notification panel to see it.'
              : 'Notifikasi terkirim. Buka panel notifikasi untuk melihatnya.',
        null => null,
      };
    } catch (_) {
      message = english
          ? 'Could not update recommendations. Check your connection and try again.'
          : 'Rekomendasi belum bisa diperbarui. Cek koneksi lalu coba lagi.';
    }
    if (mounted && message != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: context.textHintColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: context.surfaceElevatedColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimaryColor,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondaryColor,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
