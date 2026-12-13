import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/cafe_entity.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/review_chip.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/themed_map_tile_layer.dart';

class CafeDetailScreen extends ConsumerWidget {
  final String cafeId;
  const CafeDetailScreen({super.key, required this.cafeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cafeAsync = ref.watch(cafeDetailProvider(cafeId));

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: cafeAsync.when(
        data: (cafe) => _CafeDetailBody(cafe: cafe),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ),
    );
  }
}

class _CafeDetailBody extends ConsumerWidget {
  final CafeEntity cafe;
  const _CafeDetailBody({required this.cafe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final priceRange = cafe.priceRange?.trim();
    final openingHours = (cafe.openingHours ?? '')
        .split(RegExp(r'[;\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n');

    return CustomScrollView(
      slivers: [
        // ---- App Bar with mini-map / image ----
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: context.backgroundColor,
          flexibleSpace: FlexibleSpaceBar(
            background: _MiniMapHeader(cafe: cafe),
          ),
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: context.surfaceColor.withValues(alpha: 0.95),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: context.textPrimaryColor,
                ),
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
                          style: TextStyle(
                            color: context.textSecondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: context.textSecondaryColor,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        cafe.address,
                        style: TextStyle(
                          color: context.textSecondaryColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ---- Opening Hours & Price Range ----
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: context.textSecondaryColor,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        openingHours.isEmpty
                            ? 'Jadwal belum tersedia'
                            : openingHours,
                        style: TextStyle(
                          color: context.textSecondaryColor,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.payments_rounded,
                      color: context.textSecondaryColor,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        priceRange == null || priceRange.isEmpty
                            ? strings.priceUnavailable
                            : priceRange,
                        style: TextStyle(
                          color: context.textSecondaryColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                const SizedBox(height: 12),

                // ---- External Navigation Button ----
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final url = Uri.parse(
                        'https://www.google.com/maps/search/?api=1&query=${cafe.latitude},${cafe.longitude}',
                      );
                      if (await canLaunchUrl(url)) {
                        await launchUrl(
                          url,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not open Google Maps'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.map_rounded),
                    label: const Text('Arahkan di Google Maps'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.darkBackground,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Divider(color: context.dividerColor),
                const SizedBox(height: 20),

                // ---- ABSA Results ----
                if (cafe.absa.isNotEmpty) ...[
                  Text(
                    strings.sentimentAnalysis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.sentimentAnalysisDescription,
                    style: TextStyle(
                      color: context.textSecondaryColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final aspect in cafe.absa)
                        ReviewChip(
                          aspect: aspect,
                          label: strings.absaAspectLabel(aspect.aspect),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(color: context.dividerColor),
                  const SizedBox(height: 20),
                ],

                // ---- Categories ----
                if (cafe.categories.isNotEmpty) ...[
                  Text(
                    'Categories',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: cafe.categories
                        .map((c) => Chip(label: Text(c)))
                        .toList(),
                  ),
                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniMapHeader extends StatefulWidget {
  final CafeEntity cafe;
  const _MiniMapHeader({required this.cafe});

  @override
  State<_MiniMapHeader> createState() => _MiniMapHeaderState();
}

class _MiniMapHeaderState extends State<_MiniMapHeader> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;

  Future<void> _fetchAndMoveToUserLocation() async {
    try {
      // 1. Check if GPS service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tolong nyalakan GPS/Lokasi di HP kamu.'),
            ),
          );
        }
        return;
      }

      // 2. Request permission if not already granted
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission(); // THIS TRIGGERS THE POPUP
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Izin lokasi ditolak.')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Izin lokasi diblokir permanen. Buka setting HP untuk mengubahnya.',
              ),
            ),
          );
        }
        return;
      }

      // 3. Fetch the current high-accuracy position
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mencari lokasi kamu...'),
            duration: Duration(seconds: 1),
          ),
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final userLatLng = LatLng(position.latitude, position.longitude);

      // Update local state to render the blue dot
      if (mounted) {
        setState(() {
          _userLocation = userLatLng;
        });
      }

      // Smoothly animate/move the map to the user's location
      _mapController.move(userLatLng, 15);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafePoint = LatLng(widget.cafe.latitude, widget.cafe.longitude);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: cafePoint,
            initialZoom: 16,
            backgroundColor: context.backgroundColor,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            const ThemedMapTileLayer(),
            MarkerLayer(
              markers: [
                // 1. Cafe Location Marker
                Marker(
                  point: cafePoint,
                  width: 50,
                  height: 50,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.redAccent,
                    size: 50,
                  ),
                ),
                // 2. User Location Marker (Blue Dot)
                if (_userLocation != null)
                  Marker(
                    point: _userLocation!,
                    width: 20,
                    height: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        // Floating Action Button Overlay
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: context.surfaceColor,
            onPressed: _fetchAndMoveToUserLocation,
            child: const Icon(
              Icons.my_location_rounded,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
