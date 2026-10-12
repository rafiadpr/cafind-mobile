// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cafe_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CafeModel _$CafeModelFromJson(Map<String, dynamic> json) => _CafeModel(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  rating: (json['rating'] as num).toDouble(),
  reviewCount: (json['review_count'] as num).toInt(),
  imageUrl: json['image_url'] as String?,
  openingHours: json['opening_hours'] as String?,
  priceRange: json['price_range'] as String?,
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  absa:
      (json['absa'] as List<dynamic>?)
          ?.map((e) => AspectSentimentModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$CafeModelToJson(_CafeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'rating': instance.rating,
      'review_count': instance.reviewCount,
      'image_url': instance.imageUrl,
      'opening_hours': instance.openingHours,
      'price_range': instance.priceRange,
      'categories': instance.categories,
      'absa': instance.absa,
    };

_AspectSentimentModel _$AspectSentimentModelFromJson(
  Map<String, dynamic> json,
) => _AspectSentimentModel(
  aspect: json['aspect'] as String,
  sentiment: json['sentiment'] as String,
  confidence: (json['confidence'] as num).toDouble(),
);

Map<String, dynamic> _$AspectSentimentModelToJson(
  _AspectSentimentModel instance,
) => <String, dynamic>{
  'aspect': instance.aspect,
  'sentiment': instance.sentiment,
  'confidence': instance.confidence,
};
