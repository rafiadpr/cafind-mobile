import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/cafe_entity.dart';

/// Displays a single ABSA aspect-sentiment result as a styled chip.
/// Color-coded: green for positive, red for negative, grey for neutral.
class ReviewChip extends StatelessWidget {
  final AspectSentiment aspect;
  final String? label;
  final bool compact;
  const ReviewChip({
    super.key,
    required this.aspect,
    this.label,
    this.compact = false,
  });

  Color _textColor(BuildContext context) {
    switch (aspect.sentiment) {
      case 'positive':
        return context.isDarkMode
            ? AppColors.success
            : AppColors.sentimentPositive;
      case 'negative':
        return context.isDarkMode
            ? Colors.red.shade300
            : AppColors.sentimentNegative;
      default:
        return context.textSecondaryColor;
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
    final textColor = _textColor(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _icon,
          style: TextStyle(
            color: textColor,
            fontSize: compact ? 12 : null,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: compact ? 3 : 5),
        Flexible(
          child: Text(
            label ?? aspect.aspect,
            style: TextStyle(
              color: compact ? context.textPrimaryColor : textColor,
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: compact ? 4 : 6),
        Text(
          '$confidencePct%',
          style: TextStyle(
            color: compact ? context.textSecondaryColor : textColor,
            fontSize: 11,
          ),
        ),
      ],
    );

    if (compact) return content;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: textColor.withValues(alpha: 0.4)),
      ),
      child: content,
    );
  }
}
