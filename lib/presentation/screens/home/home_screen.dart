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
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                strings.searchBarHint,
                style: TextStyle(
                  color: context.textHintColor,
                  fontSize: 14,
                  letterSpacing: 0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),

            //   decoration: BoxDecoration(
            //     color: AppColors.primary.withValues(alpha: 0.15),
            //     borderRadius: BorderRadius.circular(8),
            //   ),
            //   child: const Text(
            //     'AI',
            //     style: TextStyle(
            //       color: AppColors.primary,
            //       fontSize: 11,
            //       fontWeight: FontWeight.w700,
            //       letterSpacing: 1,
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CafeCard — the main list item (TC-11: bookmark button added)
// ─────────────────────────────────────────────────────────────────────────────

class _CafeCard extends ConsumerWidget {
  final CafeUiModel cafe;
  final VoidCallback onTap;

  const _CafeCard({required this.cafe, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    // TC-11: Watch saved state reactively
    final savedIds = ref.watch(savedCafesProvider);
    final isSaved = savedIds.contains(cafe.id);

    // Determine relevance badge color
    final relevance = cafe.relevanceScore;
    final relevanceColor = relevance >= 0.9
        ? const Color(0xFF4CAF50)   // green — great match
        : relevance >= 0.75
            ? AppColors.primary      // amber — good match
            : context.textSecondaryColor; // moderate match

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceElevatedColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.25 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: name + relevance badge + bookmark ────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Coffee cup icon placeholder (swap with NetworkImage later)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_cafe_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cafe name
                        Text(
                          cafe.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimaryColor,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Address
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 13,
                              color: context.textHintColor,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cafe.address,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.textSecondaryColor,
                                  height: 1.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 4),

                  // Relevance score badge
                  _RelevanceBadge(
                    percent: cafe.relevancePercent,
                    label: strings.matchPercent,
                    color: relevanceColor,
                  ),

                  // TC-11: Bookmark button
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isSaved ? AppColors.primary : context.textHintColor,
                      size: 22,
                    ),
                    onPressed: () {
                      ref.read(savedCafesProvider.notifier).toggle(cafe.id);
                    },
                    tooltip: isSaved ? strings.removeSavedCafe : strings.saveCafe,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),


            const SizedBox(height: 14),

            // ── Divider ───────────────────────────────────────────────────
            const Divider(
              height: 1,
              color: AppColors.border,
              indent: 16,
              endIndent: 16,
            ),

            const SizedBox(height: 12),

            // ── TC-13: ABSA mini scores row (Price, Taste, Service) ───────
            if (cafe.absaScores.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _AbsaMiniRow(
                  scores: {
                    for (final key in ['Price', 'Taste', 'Service'])
                      if (cafe.absaScores.containsKey(key))
                        key: cafe.absaScores[key]!,
                  },
                ),
              ),

            const SizedBox(height: 12),


            // ── Tags + rating footer ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: [
                  // Tags (scrollable)
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: cafe.tags
                            .map((tag) => Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: _TagChip(label: tag),
                                ))
                            .toList(),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Star rating
                  _StarRating(rating: cafe.overallRating),
                ],
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _RelevanceBadge — circular % indicator
// ─────────────────────────────────────────────────────────────────────────────

class _RelevanceBadge extends StatelessWidget {
  final String percent;
  final String label;
  final Color color;

  const _RelevanceBadge({
    required this.percent,
    this.label = 'match',
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        // color: color.withValues(alpha: 0.15),
        // borderRadius: BorderRadius.circular(10),
        // border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      // child: Column(
      //   mainAxisSize: MainAxisSize.min,
      //   children: [
      //     Text(
      //       percent,
      //       style: TextStyle(
      //         fontSize: 14,
      //         fontWeight: FontWeight.w800,
      //         color: color,
      //       ),
      //     ),
      //     Text(
      //       label,
      //       style: TextStyle(
      //         fontSize: 9,
      //         color: color.withValues(alpha: 0.8),

      //         letterSpacing: 0.5,
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _AbsaMiniRow — compact per-aspect score indicators
// ─────────────────────────────────────────────────────────────────────────────

class _AbsaMiniRow extends StatelessWidget {
  final Map<String, double> scores;

  const _AbsaMiniRow({required this.scores});

  Color _barColor(double value) {
    if (value >= 0.85) return const Color(0xFF4CAF50);
    if (value >= 0.65) return AppColors.primary;
    return const Color(0xFF78716C);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: scores.entries.map((e) {
        final color = _barColor(e.value);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.key,
                  style: TextStyle(
                    fontSize: 10,
                    color: context.textHintColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),
                Stack(
                  children: [
                    // Track
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // Fill
                    FractionallySizedBox(
                      widthFactor: e.value,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${(e.value * 100).round()}%',
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _TagChip — small rounded label chip
// ─────────────────────────────────────────────────────────────────────────────

class _TagChip extends StatelessWidget {
  final String label;

  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: context.textSecondaryColor,
          fontWeight: FontWeight.w500,
        ),
      ),

    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _StarRating
// ─────────────────────────────────────────────────────────────────────────────

class _StarRating extends StatelessWidget {
  final double rating;

  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.starFilled, size: 16),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _IconCircleButton
// ─────────────────────────────────────────────────────────────────────────────

class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.surfaceElevatedColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor),
        ),
        child: Icon(icon, color: context.textSecondaryColor, size: 20),
      ),
    );
  }
}
