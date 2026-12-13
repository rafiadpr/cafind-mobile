import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../core/constants/app_colors.dart';

/// Keep the same OSM tiles in both themes; invert only the dark theme's tiles.
class ThemedMapTileLayer extends StatelessWidget {
  const ThemedMapTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.cafind.cafind',
      maxZoom: 19,
    );
    if (!context.isDarkMode) return tiles;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -1,
        0,
        0,
        0,
        255,
        0,
        -1,
        0,
        0,
        255,
        0,
        0,
        -1,
        0,
        255,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: tiles,
    );
  }
}
