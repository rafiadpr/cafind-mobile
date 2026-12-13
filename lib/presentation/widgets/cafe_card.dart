import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/cafe_entity.dart';

String _reviewDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Reusable card widget for displaying a cafe in list and search results.
class CafeCard extends StatelessWidget {
  final CafeEntity cafe;
  final VoidCallback onTap;
  final bool showTopAspect;
  final String? matchLabel;

  const CafeCard({
    super.key,
    required this.cafe,
    required this.onTap,
    this.showTopAspect = true,
    this.matchLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: context.surfaceElevatedColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.local_cafe_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      cafe.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: context.textPrimaryColor,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Address
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: context.textHintColor,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            cafe.address,
                            style: TextStyle(
                              color: context.textSecondaryColor,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Rating + review count + top ABSA chip
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.starFilled,
                          size: 15,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          cafe.rating.toStringAsFixed(1),
                          style: TextStyle(
                            color: context.textPrimaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${cafe.reviewCount})',
                          style: TextStyle(
                            color: context.textHintColor,
                            fontSize: 12,
                          ),
                        ),

                        // Show top positive ABSA aspect if available
                        if (showTopAspect && cafe.absa.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          _TopAspectBadge(
                            aspect: cafe.absa
                                .where((a) => a.sentiment == 'positive')
                                .fold<AspectSentiment?>(
                                    null,
                                    (best, a) =>
                                        best == null ||
                                                a.confidence > best.confidence
                                            ? a
                                            : best),
                          ),
                        ],
                      ],
                    ),
                    if (matchLabel case final label?) ...[
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: TextStyle(
                          color: context.textPrimaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (cafe.reviewExcerpt case final excerpt?)
                        Text(
                          '“$excerpt”',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.textSecondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      if (cafe.reviewPublishedAt?.toLocal() case final date?)
                        Text(
                          _reviewDate(date),
                          style: TextStyle(
                            color: context.textSecondaryColor,
                            fontSize: 12,
                          ),
                        ),
                    ],
                    for (final evidence in cafe.criterionEvidence) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${evidence.criterion} · ${_reviewDate(evidence.publishedAt.toLocal())}',
                        style: TextStyle(
                          color: context.textPrimaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '“${evidence.excerpt}”',
                        style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                color: context.textHintColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopAspectBadge extends StatelessWidget {
  final AspectSentiment? aspect;
  const _TopAspectBadge({this.aspect});

  @override
  Widget build(BuildContext context) {
    if (aspect == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.sentimentPositive.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.sentimentPositive.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        '✓ ${aspect!.aspect}',
        style: const TextStyle(
          color: AppColors.sentimentPositive,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
