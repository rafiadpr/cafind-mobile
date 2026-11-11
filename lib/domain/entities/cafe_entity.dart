import 'package:equatable/equatable.dart';

enum CafeSearchMatch { name, review, partial, popular }

class CafeCriterionEvidence extends Equatable {
  final String criterion;
  final String excerpt;
  final DateTime publishedAt;

  const CafeCriterionEvidence(this.criterion, this.excerpt, this.publishedAt);

  @override
  List<Object> get props => [criterion, excerpt, publishedAt];
}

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
  final List<AspectSentiment> absa;
  final CafeSearchMatch? searchMatch;
  final String? reviewExcerpt;
  final DateTime? reviewPublishedAt;
  final bool? matchesAllCriteria;
  final List<CafeCriterionEvidence> criterionEvidence;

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
    this.searchMatch,
    this.reviewExcerpt,
    this.reviewPublishedAt,
    this.matchesAllCriteria,
    this.criterionEvidence = const [],
  });

  @override
  List<Object?> get props => [
        id, name, address, latitude, longitude,
        rating, reviewCount, imageUrl, openingHours, priceRange, categories, absa,
        searchMatch, reviewExcerpt, reviewPublishedAt, matchesAllCriteria, criterionEvidence,
      ];
}

/// Sentiment for one aspect, with a score on a 0 to 1 scale.
class AspectSentiment extends Equatable {
  final String aspect;       // e.g. 'wifi', 'harga', 'suasana', 'pelayanan'
  final String sentiment;    // 'positive' | 'negative' | 'neutral'
  final double confidence;

  const AspectSentiment({
    required this.aspect,
    required this.sentiment,
    required this.confidence,
  });

  @override
  List<Object> get props => [aspect, sentiment, confidence];
}
