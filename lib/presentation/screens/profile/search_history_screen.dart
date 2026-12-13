import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/search_history_entry.dart';
import '../../providers/language_provider.dart';
import '../../providers/search_history_provider.dart';

class SearchHistoryScreen extends ConsumerStatefulWidget {
  const SearchHistoryScreen({super.key});

  @override
  ConsumerState<SearchHistoryScreen> createState() =>
      _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends ConsumerState<SearchHistoryScreen> {
  bool _updating = false;

  Future<void> _remove({String? key}) async {
    final uid = ref.read(googleUserIdProvider);
    if (uid == null || _updating) return;
    if (key == null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus semua riwayat?'),
          content: const Text(
            'Semua riwayat pencarian akun ini di perangkat ini akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus riwayat'),
            ),
          ],
        ),
      );
      if (!mounted ||
          confirmed != true ||
          ref.read(googleUserIdProvider) != uid) {
        return;
      }
    }
    setState(() => _updating = true);
    try {
      final repository = ref.read(searchHistoryRepositoryProvider);
      if (key == null) {
        await repository.clear(uid);
      } else {
        await repository.remove(uid, key);
      }
      if (mounted) ref.invalidate(searchHistoryProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Riwayat gagal dihapus. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  void _searchAgain(SearchHistoryEntry entry) {
    final uri = Uri(
      path: AppRoutes.search,
      queryParameters: entry.isFilter
          ? <String, dynamic>{'aspect': entry.aspects}
          : {'query': entry.query},
    );
    context.go(uri.toString());
  }

  String _timestamp(DateTime value) {
    final date = value.toLocal();
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(date.day)}/${pad(date.month)}/${date.year} • ${pad(date.hour)}:${pad(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(googleUserIdProvider);
    final history = uid == null ? null : ref.watch(searchHistoryProvider);
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(ref.watch(stringsProvider).searchHistory),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
        actions: [
          if (history?.asData?.value.isNotEmpty ?? false)
            TextButton(
              onPressed: _updating ? null : () => _remove(),
              child: const Text('Hapus semua'),
            ),
        ],
      ),
      body: uid == null
          ? const Center(child: Text('silahkan login terlebih dahulu'))
          : history!.when(
              skipLoadingOnRefresh: false,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Riwayat pencarian gagal dimuat.'),
                    TextButton(
                      onPressed: () => ref.invalidate(searchHistoryProvider),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 64,
                            color: context.textHintColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada riwayat pencarian',
                            style: TextStyle(
                              color: context.textPrimaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cari cafe untuk mulai menyimpan riwayatmu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: context.textSecondaryColor),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => context.go(AppRoutes.search),
                            child: const Text('Cari cafe'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return ListTile(
                      tileColor: context.surfaceElevatedColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: context.borderColor),
                      ),
                      leading: Icon(
                        entry.isFilter
                            ? Icons.tune_rounded
                            : Icons.search_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        entry.query,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.textPrimaryColor),
                      ),
                      subtitle: Text(
                        '${entry.isFilter ? 'Filter aspek' : 'Pencarian'} • ${_timestamp(entry.searchedAt)}',
                        style: TextStyle(color: context.textSecondaryColor),
                      ),
                      isThreeLine: true,
                      onTap: () => _searchAgain(entry),
                      trailing: IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: _updating
                            ? null
                            : () => _remove(key: entry.key),
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.textHintColor,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
