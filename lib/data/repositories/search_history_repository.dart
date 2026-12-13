import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/search_history_entry.dart';

/// Local history is namespaced by Firebase UID; guest data is never migrated.
class SearchHistoryRepository {
  SearchHistoryRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  Future<void>? _pendingWrite;
  static const maxEntries = 50;

  String _storageKey(String uid) => 'search_history_v1:$uid';

  Future<List<SearchHistoryEntry>> load(String uid) async {
    final stored = await _preferences.getString(_storageKey(uid));
    if (stored == null) return [];
    final entries = (jsonDecode(stored) as List<dynamic>)
        .map(
          (item) => SearchHistoryEntry.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    entries.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    return entries;
  }

  Future<void> add(String uid, SearchHistoryEntry entry) => _write(() async {
    final entries = await load(uid);
    final candidates = [entry, ...entries]
      ..sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    final seen = <String>{};
    final updated = candidates
        .where((item) => seen.add(item.key))
        .take(maxEntries)
        .map((item) => item.toJson())
        .toList();
    await _preferences.setString(_storageKey(uid), jsonEncode(updated));
  });

  Future<void> remove(String uid, String key) => _write(() async {
    final entries = await load(uid);
    await _preferences.setString(
      _storageKey(uid),
      jsonEncode(
        entries
            .where((item) => item.key != key)
            .map((item) => item.toJson())
            .toList(),
      ),
    );
  });

  Future<void> clear(String uid) =>
      _write(() => _preferences.remove(_storageKey(uid)));

  // Serialize read-modify-write operations, including rapid filter changes.
  Future<void> _write(Future<void> Function() operation) {
    final result = (_pendingWrite ?? Future<void>.value()).then(
      (_) => operation(),
    );
    _pendingWrite = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }
}
