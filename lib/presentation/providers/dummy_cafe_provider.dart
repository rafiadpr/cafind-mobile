/// Cafind Dummy Cafe Provider
/// ============================
/// Supplies realistic dummy [CafeUiModel] data so the UI can be built and
/// tested without a live backend.
///
/// HOW TO SWAP FOR REAL DATA (when the backend is ready):
///   1. Delete or archive this file.
///   2. In home_screen.dart, change `ref.watch(dummyCafesProvider)` to
///      `ref.watch(cafeListProvider)` (the real AsyncNotifier provider).
///   3. Ensure [CafeCard] mapping from [CafeEntity] → [CafeUiModel] is
///      handled in the card widget or at the provider level.
///
/// All ABSA scores are in 0.0–1.0 range (positive sentiment confidence).
/// All cafes are real places in Malang with realistic-ish data.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cafe_ui_model.dart';

// ---------------------------------------------------------------------------
// The dummy data provider — a simple synchronous Provider<List<CafeUiModel>>.
// When connected to the real backend, this becomes an AsyncNotifierProvider.
// ---------------------------------------------------------------------------

/// Exposes the hardcoded list of dummy cafes.
/// Watch this in the UI: `final cafes = ref.watch(dummyCafesProvider);`
final dummyCafesProvider = Provider<List<CafeUiModel>>((ref) {
  return _dummyCafes;
});

// ---------------------------------------------------------------------------
// Dummy data — 4 real Malang cafes with realistic ML output shapes
// ---------------------------------------------------------------------------

const List<CafeUiModel> _dummyCafes = [
  // ── 1. Space Roastery ────────────────────────────────────────────────────
  // Specialty-coffee focused, popular for remote workers, strong wifi.
  CafeUiModel(
    id: 'cafe-001',
    name: 'Space Roastery',
    address: 'Jl. Cendrawasih No.25, Condongcatur, Sleman, Malang',
    overallRating: 4.7,
    relevanceScore: 0.96,
    tags: ['WFC', 'Fast Wifi', 'Specialty Coffee', 'Cozy'],
    absaScores: {
      'Taste': 0.94,
      'Price': 0.68,
      'Service': 0.88,
      'Ambience': 0.91,
      'Wifi': 0.95,
    },
    popularLoadTime: 'Usually busy around 13:00 – 16:00',
    busyHourStart: 13,
    busyHourEnd: 16,
  ),

  // ── 2. Blanco Coffee ─────────────────────────────────────────────────────
  // Aesthetic and instagramable, great food menu, moderate wifi.
  CafeUiModel(
    id: 'cafe-002',
    name: 'Blanco Coffee',
    address: 'Jl. Bougenvile No.18, Baciro, Gondokusuman, Malang',
    overallRating: 4.5,
    relevanceScore: 0.88,
    tags: ['Aesthetic', 'Good Food', 'Date Spot', 'Instagramable'],
    absaScores: {
      'Taste': 0.91,
      'Price': 0.72,
      'Service': 0.85,
      'Ambience': 0.96,
      'Wifi': 0.61,
    },
    popularLoadTime: 'Usually busy around 17:00 – 21:00',
    busyHourStart: 17,
    busyHourEnd: 21,
  ),

  // ── 3. Klinik Kopi ───────────────────────────────────────────────────────
  // Local legend, house-roasted single-origin, no-frills but top quality.
  CafeUiModel(
    id: 'cafe-003',
    name: 'Klinik Kopi',
    address: 'Jl. Kaliurang KM 5 No.5b, Caturtunggal, Sleman, Malang',
    overallRating: 4.6,
    relevanceScore: 0.83,
    tags: ['Single Origin', 'Local Legend', 'Quiet', 'Affordable'],
    absaScores: {
      'Taste': 0.97,
      'Price': 0.88,
      'Service': 0.79,
      'Ambience': 0.74,
      'Wifi': 0.45,
    },
    popularLoadTime: 'Usually busy around 10:00 – 13:00',
    busyHourStart: 10,
    busyHourEnd: 13,
  ),

  // ── 4. Goedkoop Coffee ───────────────────────────────────────────────────
  // Budget-friendly, all-day working cafe, large space, stable wifi.
  CafeUiModel(
    id: 'cafe-004',
    name: 'Goedkoop Coffee',
    address: 'Jl. Colombo No.5, Karang Malang, Caturtunggal, Sleman',
    overallRating: 4.3,
    relevanceScore: 0.79,
    tags: ['Budget Friendly', 'WFC', 'Large Space', 'Open Late'],
    absaScores: {
      'Taste': 0.78,
      'Price': 0.95,
      'Service': 0.80,
      'Ambience': 0.72,
      'Wifi': 0.88,
    },
    popularLoadTime: 'Mostly quiet, busier after 19:00',
    busyHourStart: 19,
    busyHourEnd: 23,
  ),
];
