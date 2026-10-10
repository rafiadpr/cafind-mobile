import 'package:equatable/equatable.dart';

/// Core domain entity for a Cafe.
/// This is pure Dart — no JSON, no Flutter, no external dependencies.
/// The data layer maps [CafeModel] → [CafeEntity].
class CafeEntity extends Equatable {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final String? imageUrl;
  final String? openingHours;
  final String? priceRange;
  final List<String> categories;     // e.g. ['kopi', 'wifi', 'cozy']
  final List<AspectSentiment> absa;  // ABSA results from IndoBERT

  const CafeEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    this.imageUrl,
    this.openingHours,
    this.priceRange,
    this.categories = const [],
    this.absa = const [],
  });

  @override
  List<Object?> get props => [
        id, name, address, latitude, longitude,
        rating, reviewCount, imageUrl, openingHours, priceRange, categories, absa,
      ];
}

/// Represents an Aspect-Based Sentiment result from IndoBERT.
/// e.g. aspect='wifi', sentiment='positive', confidence=0.92
class AspectSentiment extends Equatable {
  final String aspect;       // e.g. 'wifi', 'harga', 'suasana', 'pelayanan'
  final String sentiment;    // 'positive' | 'negative' | 'neutral'
  final double confidence;   // 0.0 – 1.0 from the model

  const AspectSentiment({
    required this.aspect,
    required this.sentiment,
    required this.confidence,
  });

  @override
  List<Object> get props => [aspect, sentiment, confidence];
}
