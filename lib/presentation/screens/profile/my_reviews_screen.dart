/// Cafind — My Reviews Screen (TC-14)
/// =====================================
/// Displays the list of reviews the user has written.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/language_provider.dart';

class MyReviewsScreen extends ConsumerWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(strings.myReviews),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_border_rounded,
              size: 64,
              color: context.textHintColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada ulasan.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ulasan cafe yang pernah kamu tulis\nakan tampil di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.textHintColor),
            ),
          ],
        ),
      ),
    );
  }
}
