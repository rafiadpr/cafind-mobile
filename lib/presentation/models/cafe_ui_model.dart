/// Cafind — Cafe UI Model
/// ========================
/// This model represents the shape of data the UI consumes.
/// It maps exactly to the expected ML backend response so that swapping
/// dummy data for the real API only requires changing the provider.
///
/// Fields are designed to match the ML pipeline output:
///   - [relevanceScore]   → SBERT cosine similarity (0.0 – 1.0)
///   - [absaScores]       → IndoBERT ABSA per-aspect confidence scores
///   - [tags]             → Distilled tags from clustering/labeling
///   - [popularLoadTime]  → Derived from peak-hour review timestamps
///   - [busyHourStart]    → Start of peak hour window (0–23) for BusyTimeBar
///   - [busyHourEnd]      → End of peak hour window (0–23) for BusyTimeBar
library;

import 'package:equatable/equatable.dart';

// ---------------------------------------------------------------------------
// CafeUiModel
// ---------------------------------------------------------------------------

class CafeUiModel extends Equatable {
  final String id;
  final String name;
  final String address;

  /// Raw Google Maps rating (1.0 – 5.0).
  final double overallRating;

  /// SBERT semantic-search relevance to the user's query (0.0 – 1.0).
  /// 1.0 = perfect match. Displayed as a percentage in the UI.
  final double relevanceScore;

  /// Human-readable tags distilled from the ABSA model output.
  /// Examples: 'WFC', 'Quiet', 'Fast Wifi', 'Affordable', 'Instagramable'
  final List<String> tags;

  /// IndoBERT ABSA per-aspect sentiment scores.
  /// Key   → aspect label  (e.g. 'Taste', 'Price', 'Service', 'Ambience', 'Wifi')
  /// Value → positive sentiment confidence (0.0 – 1.0)
  final Map<String, double> absaScores;

  /// Peak-hour summary derived from review timestamps.
  /// Example: 'Usually busy around 19:00 – 21:00'
  final String popularLoadTime;

  /// Start hour of the busy window (0–23 inclusive). Used by BusyTimeBar (TC-13).
  final int busyHourStart;

  /// End hour of the busy window (0–23 inclusive). Used by BusyTimeBar (TC-13).
  final int busyHourEnd;

  /// Optional hero image URL. Will be null until the backend provides one.
  final String? imageUrl;

  const CafeUiModel({
    required this.id,
    required this.name,
    required this.address,
    required this.overallRating,
    required this.relevanceScore,
    required this.tags,
    required this.absaScores,
    required this.popularLoadTime,
    required this.busyHourStart,
    required this.busyHourEnd,
    this.imageUrl,
  });

  // ---------------------------------------------------------------------------
  // Convenience helpers used by the UI
  // ---------------------------------------------------------------------------

  /// Returns the aspect with the highest positive score.
  /// Used to show the single "best quality" badge on a card.
  MapEntry<String, double>? get topAbsaEntry {
    if (absaScores.isEmpty) return null;
    return absaScores.entries.reduce((a, b) => a.value >= b.value ? a : b);
  }

  /// Relevance as a rounded integer percentage string (e.g. '94%').
  String get relevancePercent =>
      '${(relevanceScore * 100).round()}%';

  @override
  List<Object?> get props => [
        id, name, address, overallRating, relevanceScore,
        tags, absaScores, popularLoadTime,
        busyHourStart, busyHourEnd, imageUrl,
      ];
}
