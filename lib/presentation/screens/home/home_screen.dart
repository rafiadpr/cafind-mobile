/// Cafind Home Screen
/// ===================
/// Displays the list of recommended cafes from [dummyCafesProvider].
/// UI is built to be swappable — see dummy_cafe_provider.dart for migration steps.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/errors/failures.dart';
import '../../../core/router/app_router.dart';
import '../../models/cafe_ui_model.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/saved_cafes_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HomeScreen
// ─────────────────────────────────────────────────────────────────────────────

/// Helper to refresh cafe list with user-friendly error handling and randomized feed.
Future<void> _handleRefresh(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(cafeListNotifierProvider.notifier).refreshRandomFeed();
  } catch (err) {
    if (context.mounted) {
      final errorMessage = err is Failure ? err.message : err.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('Gagal memperbarui data: $errorMessage')),
            ],
          ),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    // Watch the real backend provider (AsyncValue<List<CafeEntity>>)
    final asyncCafes = ref.watch(cafeListProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: context.surfaceColor,
        onRefresh: () => _handleRefresh(context, ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
          // ── Gradient Header ───────────────────────────────────────────────
          _HomeHeader(),

          // ── Search bar ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _SearchBar(),
            ),
          ),

          // ── Section title ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.recommendedForYou,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: context.textPrimaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),

                  TextButton(
                    onPressed: () => context.go(AppRoutes.search),
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(color: AppColors.primary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Cafe card list (AsyncValue handling) ──────────────────────────
          asyncCafes.when(
            data: (entities) {
              if (entities.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('Belum ada data cafe.', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ),
                );
              }

              // Map domain entity to presentation model
              final cafes = entities.map((e) {
                final absaMap = <String, double>{};
                for (final a in e.absa) {
                  if (a.sentiment == 'positive') {
                    // Title-case the aspect (e.g. 'taste' -> 'Taste')
                    final key = a.aspect.isEmpty 
                        ? a.aspect 
                        : '${a.aspect[0].toUpperCase()}${a.aspect.substring(1)}';
                    absaMap[key] = a.confidence;
                  }
                }

                return CafeUiModel(
                  id: e.id,
                  name: e.name,
                  address: e.address,
                  overallRating: e.rating,
                  relevanceScore: 0.95, // Fallback for home screen list
                  tags: e.categories.isNotEmpty ? e.categories : ['Cafe', 'Malang'],
                  absaScores: absaMap,
                  popularLoadTime: 'Usually busy / Ramai di jam 16:00 - 19:00', // Stub until peak hours API exists
                  busyHourStart: 16,
                  busyHourEnd: 19,
                  imageUrl: e.imageUrl,
                );
              }).toList();

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList.separated(
