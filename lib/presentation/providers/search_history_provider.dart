import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/search_history_repository.dart';
import '../../domain/entities/search_history_entry.dart';
import 'auth_provider.dart';

final googleUserIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.isAnonymous) return null;
  return user.providerData.any(
        (provider) => provider.providerId == 'google.com',
      )
      ? user.uid
      : null;
});

final searchHistoryRepositoryProvider = Provider((ref) {
  return SearchHistoryRepository(SharedPreferencesAsync());
});

final searchHistoryProvider =
    FutureProvider.autoDispose<List<SearchHistoryEntry>>((ref) {
      final uid = ref.watch(googleUserIdProvider);
      if (uid == null) return [];
      return ref.watch(searchHistoryRepositoryProvider).load(uid);
    });

/// History writes must not turn a successful cafe search into a search error.
Future<void> saveSearchHistory(
  Ref ref,
  String? uid,
  SearchHistoryEntry entry,
) async {
  if (uid == null || !ref.mounted) return;
  try {
    await ref.read(searchHistoryRepositoryProvider).add(uid, entry);
    if (ref.mounted) ref.invalidate(searchHistoryProvider);
  } catch (error) {
    debugPrint('Could not save search history: $error');
  }
}
