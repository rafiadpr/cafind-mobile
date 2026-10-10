import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/cafe_entity.dart';
import '../../providers/cafe_provider.dart';
import '../../widgets/review_chip.dart';
import '../../widgets/star_rating.dart';

class CafeDetailScreen extends ConsumerWidget {
  final String cafeId;
  const CafeDetailScreen({super.key, required this.cafeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cafeAsync = ref.watch(cafeDetailProvider(cafeId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: cafeAsync.when(
        data: (cafe) => _CafeDetailBody(cafe: cafe),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error)),
        ),
      ),
    );
  }
}

class _CafeDetailBody extends StatelessWidget {
  final CafeEntity cafe;
  const _CafeDetailBody({required this.cafe});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ---- App Bar with mini-map / image ----
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: AppColors.background,
          flexibleSpace: FlexibleSpaceBar(
            background: _MiniMapHeader(cafe: cafe),
          ),
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: AppColors.surface.withValues(alpha: 0.85),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + rating row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        cafe.name,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StarRating(rating: cafe.rating),
                        const SizedBox(height: 2),
                        Text(
                          '${cafe.reviewCount} reviews',
                          style: const TextStyle(
                              color: AppColors.textHint, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.textHint, size: 15),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        cafe.address,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                
                // ---- Opening Hours & Price Range ----
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        color: AppColors.textHint, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      (cafe.openingHours == null || cafe.openingHours!.isEmpty)
                          ? '0'
                          : cafe.openingHours!,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.payments_rounded,
                        color: AppColors.textHint, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      (cafe.priceRange == null || cafe.priceRange!.isEmpty)
                          ? '0'
                          : cafe.priceRange!,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                const SizedBox(height: 12),
                
                // ---- External Navigation Button ----
