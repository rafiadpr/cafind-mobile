/// Cafind — Saved Cafes Screen (TC-12)
/// =====================================
/// Displays the list of cafes the user has bookmarked.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/saved_cafes_provider.dart';

class SavedCafesScreen extends ConsumerWidget {
  const SavedCafesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final savedIds = ref.watch(savedCafesProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(strings.savedCafes),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
        elevation: 0,
      ),
      body: savedIds.isEmpty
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
              itemCount: savedIds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _SavedCafeTile(
                key: ValueKey(savedIds[i]),
                cafeId: savedIds[i],
              ),
            ),
    );
  }
}

class _SavedCafeTile extends ConsumerWidget {
  const _SavedCafeTile({super.key, required this.cafeId});

  final String cafeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cafe = ref.watch(cafeDetailProvider(cafeId));
    final strings = ref.watch(stringsProvider);
    final removeButton = IconButton(
      icon: const Icon(Icons.bookmark_rounded, color: AppColors.primary),
      tooltip: strings.removeSavedCafe,
      onPressed: () => ref.read(savedCafesProvider.notifier).toggle(cafeId),
    );

    return ListTile(
      tileColor: context.surfaceElevatedColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.borderColor),
      ),
      leading: Icon(
        cafe.hasError ? Icons.error_outline_rounded : Icons.local_cafe_rounded,
        color: cafe.hasError ? AppColors.error : AppColors.primary,
      ),
      title: Text(
        cafe.when(
          data: (value) => value.name,
          loading: () => 'Memuat cafe...',
          error: (_, _) => 'Cafe gagal dimuat',
        ),
        style: TextStyle(
          color: context.textPrimaryColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: cafe.when(
        data: (value) => Text(
          value.address,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: context.textSecondaryColor),
        ),
        loading: () => null,
        error: (_, _) => Text(
          'Coba lagi untuk memuat data cafe ini.',
          style: TextStyle(color: context.textSecondaryColor),
        ),
      ),
      onTap: cafe.asData == null
          ? null
          : () => context.push(AppRoutes.cafeDetailPath(cafeId)),
      trailing: cafe.hasError
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Coba lagi',
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: context.textSecondaryColor,
                  ),
                  onPressed: () => ref.invalidate(cafeDetailProvider(cafeId)),
                ),
                removeButton,
              ],
            )
          : removeButton,
    );
  }
}
