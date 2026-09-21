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
