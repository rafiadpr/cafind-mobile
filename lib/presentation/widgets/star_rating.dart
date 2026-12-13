import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Displays a star rating row with support for half-stars.
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final int maxStars;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 18,
    this.maxStars = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(maxStars, (i) {
          final filled = i < rating.floor();
          final half = !filled && i < rating;
          return Icon(
            half
                ? Icons.star_half_rounded
                : filled
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: (filled || half)
                ? Theme.of(context).colorScheme.primary
                : (context.isDarkMode
                      ? AppColors.starEmpty
                      : AppColors.starEmptyLight),
            size: size,
          );
        }),
        const SizedBox(width: 5),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            color: context.textPrimaryColor,
            fontSize: size * 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
