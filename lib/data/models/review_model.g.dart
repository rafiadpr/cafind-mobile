// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => _ReviewModel(
  id: json['id'] as String,
  cafeId: json['cafe_id'] as String,
  authorName: json['author_name'] as String,
  text: json['text'] as String,
  rating: (json['rating'] as num).toDouble(),
  publishedAt: DateTime.parse(json['published_at'] as String),
  aspects:
      (json['aspects'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$ReviewModelToJson(_ReviewModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'cafe_id': instance.cafeId,
      'author_name': instance.authorName,
      'text': instance.text,
      'rating': instance.rating,
      'published_at': instance.publishedAt.toIso8601String(),
      'aspects': instance.aspects,
    };
