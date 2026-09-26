import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/cafe_entity.dart';

/// Displays a single ABSA aspect-sentiment result as a styled chip.
/// Color-coded: green for positive, red for negative, grey for neutral.
class ReviewChip extends StatelessWidget {
  final AspectSentiment aspect;
  const ReviewChip({super.key, required this.aspect});

  Color get _bgColor {
    switch (aspect.sentiment) {
      case 'positive':
        return AppColors.sentimentPositive.withValues(alpha: 0.12);
      case 'negative':
        return AppColors.sentimentNegative.withValues(alpha: 0.12);
      default:
        return AppColors.sentimentNeutral.withValues(alpha: 0.12);
    }
  }

  Color get _borderColor {
    switch (aspect.sentiment) {
      case 'positive':
        return AppColors.sentimentPositive.withValues(alpha: 0.4);
      case 'negative':
        return AppColors.sentimentNegative.withValues(alpha: 0.4);
      default:
        return AppColors.sentimentNeutral.withValues(alpha: 0.4);
    }
  }

  Color get _textColor {
    switch (aspect.sentiment) {
      case 'positive':
        return AppColors.sentimentPositive;
      case 'negative':
        return AppColors.sentimentNegative;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _icon {
    switch (aspect.sentiment) {
      case 'positive':
        return '✓';
      case 'negative':
        return '✗';
      default:
        return '~';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show confidence as a percentage alongside the label
    final confidencePct = (aspect.confidence * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _icon,
            style: TextStyle(color: _textColor, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 5),
          Text(
            aspect.aspect,
            style: TextStyle(
              color: _textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$confidencePct%',
            style: TextStyle(
              color: _textColor.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
