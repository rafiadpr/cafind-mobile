import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/review_entity.dart';

part 'review_model.freezed.dart';
part 'review_model.g.dart';

@freezed
abstract class ReviewModel with _$ReviewModel {
  const factory ReviewModel({
    required String id,
    @JsonKey(name: 'cafe_id') required String cafeId,
    @JsonKey(name: 'author_name') required String authorName,
    required String text,
    required double rating,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @Default([]) List<String> aspects,
  }) = _ReviewModel;

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);
}

extension ReviewModelMapper on ReviewModel {
  ReviewEntity toEntity() => ReviewEntity(
        id: id,
        cafeId: cafeId,
        authorName: authorName,
        text: text,
        rating: rating,
        publishedAt: publishedAt,
        aspects: aspects,
      );
}
