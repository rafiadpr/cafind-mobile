/// Cafind — Saved Cafes Screen (TC-12)
/// =====================================
/// Displays the list of cafes the user has bookmarked.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/dummy_cafe_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/saved_cafes_provider.dart';

class SavedCafesScreen extends ConsumerWidget {
  const SavedCafesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final savedIds = ref.watch(savedCafesProvider);
    final allCafes = ref.watch(dummyCafesProvider);

    // Filter dummy cafes to only show saved ones
    final savedCafes = allCafes.where((c) => savedIds.contains(c.id)).toList();

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(strings.savedCafes),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
        elevation: 0,
      ),
      body: savedCafes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 64,
                    color: context.textHintColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada cafe tersimpan.\nTambahkan dengan menekan ikon bookmark.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.textSecondaryColor),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: savedCafes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final cafe = savedCafes[i];
                return ListTile(
                  tileColor: context.surfaceElevatedColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: context.borderColor),
                  ),
                  leading: const Icon(
                    Icons.local_cafe_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    cafe.name,
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    cafe.address,
                    style: TextStyle(color: context.textSecondaryColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.bookmark_rounded,
                      color: AppColors.primary,
                    ),
                    onPressed: () =>
                        ref.read(savedCafesProvider.notifier).toggle(cafe.id),
                    tooltip: strings.removeSavedCafe,
                  ),
                );
              },
            ),
    );
  }
}
