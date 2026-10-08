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
                  itemCount: cafes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, i) => _CafeCard(
                    cafe: cafes[i],
                    onTap: () => context.push(AppRoutes.cafeDetailPath(cafes[i].id)),
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator())),
            ),
            error: (err, stack) {
              debugPrint('🚨 [HomeScreen] Error loading cafes: $err');
              debugPrint('   StackTrace: $stack');
              final errorMessage = err is Failure ? err.message : err.toString();
              return SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 64,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Gagal terhubung ke server.\n$errorMessage',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _handleRefresh(context, ref),
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
}

// ─────────────────────────────────────────────────────────────────────────────
// _HomeHeader — SliverAppBar with ambient gradient
// ─────────────────────────────────────────────────────────────────────────────

class _HomeHeader extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return SliverAppBar(
      expandedHeight: 140,
      floating: true,
      snap: true,
      backgroundColor: context.backgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Ambient amber glow from the top-left
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.8, -1.0),
                  radius: 1.4,
                  colors: [
                    const Color(0x33E8A838), // primary amber, 20% opacity
                    context.backgroundColor,
                  ],
                ),
              ),
            ),
            // Header content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // App name + tagline
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Caf',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: context.textPrimaryColor,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'ind',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              strings.appTagline,
                              style: TextStyle(
                                fontSize: 13,
                                color: context.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),

                        // Action buttons: Refresh and Map
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              color: AppColors.primary,
                              tooltip: 'Refresh',
                              style: IconButton.styleFrom(
                                backgroundColor: context.surfaceElevatedColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: context.borderColor),
                                ),
                                minimumSize: const Size(42, 42),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () => _handleRefresh(context, ref),
                            ),
                            const SizedBox(width: 8),

                            // Map icon button
                            _IconCircleButton(
                              icon: Icons.map_outlined,
                              onTap: () => context.go(AppRoutes.map),
                            ),
                          ],
                        ),

                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _SearchBar — static tap-target (real search is on the Search screen)
// ─────────────────────────────────────────────────────────────────────────────

class _SearchBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return GestureDetector(
      onTap: () => context.go(AppRoutes.search),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
