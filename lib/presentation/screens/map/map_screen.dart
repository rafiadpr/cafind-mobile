import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/cafe_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Malang central cluster coordinate (-7.9628, 112.6278)
  static const _malangCenter = LatLng(-7.9628, 112.6278);
  final _mapController = MapController();
  LatLng? _userLocation;
  bool _isLocating = false;

  Future<void> _fetchAndCenterUserLocation() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      // 1. Cek apakah layanan lokasi aktif
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Layanan lokasi (GPS) tidak aktif. Silakan aktifkan GPS.'),
            ),
          );
        }
        return;
      }

      // 2. Cek status izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Izin akses lokasi ditolak.'),
              ),
            );
          }
          return;
        }
      }

      // Jika izin ditolak permanen, arahkan ke App Settings
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Izin lokasi ditolak permanen. Buka pengaturan aplikasi untuk mengizinkan.',
              ),
              action: SnackBarAction(
                label: 'Pengaturan',
                textColor: AppColors.primary,
                onPressed: () => Geolocator.openAppSettings(),
              ),
            ),
          );
        }
        return;
      }

      // 3. Ambil koordinat terkini pengguna
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final userLatLng = LatLng(position.latitude, position.longitude);

      if (mounted) {
        setState(() {
          _userLocation = userLatLng;
        });
      }

      // 4. Gerakkan kamera peta ke titik pengguna
      _mapController.move(userLatLng, 15.0);
    } catch (e, stackTrace) {
      debugPrint('Error getting user location: $e\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mendapatkan lokasi: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch dedicated mapCafesProvider (loads up to 50 cafes with coordinates)
    final cafesAsync = ref.watch(mapCafesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _malangCenter,
              initialZoom: 13.0,
              backgroundColor: AppColors.background,
            ),
            children: [
              // OpenStreetMap dark tile layer
              ColorFiltered(
                colorFilter: const ColorFilter.matrix([
                  -1,  0,  0, 0, 255,
                   0, -1,  0, 0, 255,
                   0,  0, -1, 0, 255,
                   0,  0,  0, 1,   0,
                ]),
                child: TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.cafind.cafind',
                  maxZoom: 19,
                ),
              ),

              // Cafe markers (30–50 pins rendered smoothly)
              cafesAsync.when(
                data: (cafes) => MarkerLayer(
