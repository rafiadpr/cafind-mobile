import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/language_provider.dart';

/// Persistent bottom navigation shell.
/// Wraps the four main tabs with reactive localization and theme adaptation:
/// Discover/Eksplorasi · Map/Peta · Search/Pencarian · Profile/Profil.
class AppShell extends ConsumerWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    final tabs = [
      _TabItem(
        icon: Icons.local_cafe_rounded,
        label: strings.navDiscover,
        path: AppRoutes.home,
      ),
      _TabItem(
        icon: Icons.map_rounded,
        label: strings.navMap,
        path: AppRoutes.map,
      ),
      _TabItem(
        icon: Icons.search_rounded,
        label: strings.navSearch,
        path: AppRoutes.search,
      ),
      _TabItem(
        icon: Icons.person_rounded,
        label: strings.navProfile,
        path: AppRoutes.profile,
      ),
    ];

    final location = GoRouterState.of(context).uri.path;
    final currentIndex = tabs.indexWhere((t) => location.startsWith(t.path));
    final validIndex = currentIndex < 0 ? 0 : currentIndex;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.borderColor, width: 1)),
        ),
        child: NavigationBar(
          backgroundColor: context.surfaceColor,
          indicatorColor: AppColors.primary.withValues(alpha: 0.15),
          selectedIndex: validIndex,
          onDestinationSelected: (i) => context.go(tabs[i].path),
          destinations: tabs
              .map(
                (t) => NavigationDestination(
                  icon: Icon(t.icon, color: context.textHintColor),
                  selectedIcon: Icon(t.icon, color: AppColors.primary),
                  label: t.label,
                ),
              )
              .toList(),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  final String path;
  const _TabItem({required this.icon, required this.label, required this.path});
}
