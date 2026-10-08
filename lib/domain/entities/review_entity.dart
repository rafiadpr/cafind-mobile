import 'package:equatable/equatable.dart';

/// Domain entity for a user Review.
class ReviewEntity extends Equatable {
  final String id;
  final String cafeId;
  final String authorName;
  final String text;
  final double rating;
  final DateTime publishedAt;
  final List<String> aspects; // Aspects extracted by IndoBERT

  const ReviewEntity({
    required this.id,
    required this.cafeId,
    required this.authorName,
    required this.text,
    required this.rating,
    required this.publishedAt,
    this.aspects = const [],
  });

  @override
  List<Object> get props => [id, cafeId, authorName, text, rating, publishedAt];
}
