import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/cafe_entity.dart';

part 'cafe_model.freezed.dart';
part 'cafe_model.g.dart';

typedef CafeSearchItemModel = ({
  CafeModel cafe,
  CafeSearchMatch? match,
  String? reviewExcerpt,
  DateTime? reviewPublishedAt,
});

/// Data model for a Cafe — mirrors the backend JSON response.
/// Uses Freezed for immutability and json_serializable for JSON mapping.
@freezed
abstract class CafeModel with _$CafeModel {
  const factory CafeModel({
    required String id,
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    required double rating,
    @JsonKey(name: 'review_count') required int reviewCount,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'opening_hours') String? openingHours,
    @JsonKey(name: 'price_range') String? priceRange,
    @Default([]) List<String> categories,
    @Default([]) List<AspectSentimentModel> absa,
  }) = _CafeModel;

  factory CafeModel.fromJson(Map<String, dynamic> json) {
    try {
      // Normalize camelCase and snake_case keys from backend schema variations
      final normalized = Map<String, dynamic>.from(json);
      if (!normalized.containsKey('opening_hours') && normalized.containsKey('openingHours')) {
        normalized['opening_hours'] = normalized['openingHours'];
      }
      if (!normalized.containsKey('price_range') && normalized.containsKey('priceRange')) {
        normalized['price_range'] = normalized['priceRange'];
      }
      if (!normalized.containsKey('review_count') && normalized.containsKey('reviewCount')) {
        normalized['review_count'] = normalized['reviewCount'];
      }
      if (!normalized.containsKey('image_url') && normalized.containsKey('imageUrl')) {
        normalized['image_url'] = normalized['imageUrl'];
      }

      return _$CafeModelFromJson(normalized);
    } catch (e, stackTrace) {
      debugPrint('🚨 [CafeModel.fromJson] Failed to deserialize cafe JSON!');
      debugPrint('   Error: $e');
      debugPrint('   Payload: $json');
      debugPrint('   StackTrace: $stackTrace');
      rethrow;
    }
  }
}

@freezed
abstract class AspectSentimentModel with _$AspectSentimentModel {
  const factory AspectSentimentModel({
    required String aspect,
    required String sentiment,
    required double confidence,
  }) = _AspectSentimentModel;

  factory AspectSentimentModel.fromJson(Map<String, dynamic> json) {
    try {
      return _$AspectSentimentModelFromJson(json);
    } catch (e, stackTrace) {
      debugPrint('🚨 [AspectSentimentModel.fromJson] Failed to deserialize sentiment JSON: $e');
      debugPrint('   Payload: $json');
      debugPrint('   StackTrace: $stackTrace');
      rethrow;
    }
  }
}

// --- Mapper extension ---

extension CafeModelMapper on CafeModel {
  /// Maps this data model to the domain [CafeEntity].
  CafeEntity toEntity({
    CafeSearchMatch? searchMatch,
    String? reviewExcerpt,
    DateTime? reviewPublishedAt,
    bool? matchesAllCriteria,
    List<CafeCriterionEvidence> criterionEvidence = const [],
  }) =>
      CafeEntity(
        id: id,
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        rating: rating,
        reviewCount: reviewCount,
        imageUrl: imageUrl,
        openingHours: openingHours,
        priceRange: priceRange,
        categories: categories,
        absa: absa.map((a) => a.toEntity()).toList(),
        searchMatch: searchMatch,
        reviewExcerpt: reviewExcerpt,
        reviewPublishedAt: reviewPublishedAt,
        matchesAllCriteria: matchesAllCriteria,
        criterionEvidence: criterionEvidence,
      );
}

extension AspectSentimentModelMapper on AspectSentimentModel {
  AspectSentiment toEntity() => AspectSentiment(
        aspect: aspect,
        sentiment: sentiment,
        confidence: confidence,
      );
}
