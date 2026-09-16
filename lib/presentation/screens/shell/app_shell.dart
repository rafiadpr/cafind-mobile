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
