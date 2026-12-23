/// Cafind — Saved Cafes Provider
/// ================================
/// Persistent store for bookmarked cafe IDs (TC-11, TC-12) backed by
/// SharedPreferencesAsync and scoped per Firebase UID.
library;

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Providers
// ─────────────────────────────────────────────────────────────────────────────

final savedCafesPreferencesProvider = Provider<SharedPreferencesAsync?>((ref) {
  try {
    return SharedPreferencesAsync();
  } catch (error) {
    debugPrint('Saved cafes persistence unavailable: $error');
    return null;
  }
});

final savedCafesStorageKeyProvider = Provider<String>((ref) {
  if (Firebase.apps.isEmpty) return 'saved_cafes_v1:local';
  final uid =
      ref.watch(currentUserProvider)?.uid ??
      FirebaseAuth.instance.currentUser?.uid;
  if (uid == null || uid.isEmpty) return 'saved_cafes_v1:local';
  return 'saved_cafes_v1:$uid';
});

final savedCafesProvider =
    NotifierProvider<SavedCafesNotifier, List<String>>(SavedCafesNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Notifier
// ─────────────────────────────────────────────────────────────────────────────

class SavedCafesNotifier extends Notifier<List<String>> {
  int _loadToken = 0;
  String _activeKey = 'saved_cafes_v1:local';
  bool _loaded = false;
  bool _mutatedBeforeLoad = false;
  bool _clearedBeforeLoad = false;
  final List<String> _addedBeforeLoad = [];
  final Set<String> _removedBeforeLoad = {};
  Future<void>? _pendingWrite;

  @override
  List<String> build() {
    final key = ref.watch(savedCafesStorageKeyProvider);
    _activeKey = key;
    _loaded = false;
    _mutatedBeforeLoad = false;
    _clearedBeforeLoad = false;
    _addedBeforeLoad.clear();
    _removedBeforeLoad.clear();
    final token = ++_loadToken;
    unawaited(_load(key, token));
    return [];
  }

  Future<void> _load(String key, int token) async {
    try {
      final preferences = ref.read(savedCafesPreferencesProvider);
      if (preferences == null) {
        if (ref.mounted && token == _loadToken) _loaded = true;
        return;
      }
      final stored = await preferences.getStringList(key) ?? const <String>[];
      if (!ref.mounted || token != _loadToken) return;
      if (_clearedBeforeLoad) {
        _loaded = true;
        if (state.isNotEmpty) {
          final snapshot = List<String>.of(state);
          _enqueueWrite(() => preferences.setStringList(key, snapshot));
        }
        return;
      }

      final deduplicated = <String>[];
      final seen = <String>{};
      for (final id in stored) {
        if (id.isNotEmpty && seen.add(id)) {
          deduplicated.add(id);
        }
      }

      if (!_mutatedBeforeLoad) {
        _loaded = true;
        if (!listEquals(state, deduplicated)) {
          state = deduplicated;
        }
        return;
      }

      final merged = <String>[
        for (final id in deduplicated)
          if (!_removedBeforeLoad.contains(id)) id,
        for (final id in _addedBeforeLoad)
          if (!deduplicated.contains(id)) id,
      ];
      _loaded = true;
      state = merged;
      _enqueueWrite(() => preferences.setStringList(key, merged));
    } catch (error) {
      if (ref.mounted && token == _loadToken) {
        _loaded = true;
      }
      debugPrint('Could not load saved cafes: $error');
    }
  }

  void _enqueueWrite(Future<void> Function() operation) {
    final next = (_pendingWrite ?? Future<void>.value()).then((_) async {
      try {
        await operation();
      } catch (error) {
        debugPrint('Could not persist saved cafes: $error');
      }
    });
    _pendingWrite = next;
  }

  /// Waits for any in-flight storage writes to settle (useful in tests).
  @visibleForTesting
  Future<void> flushPersistence() => _pendingWrite ?? Future<void>.value();

  /// Toggle bookmark state for [cafeId].
  /// Returns true if the cafe was added, false if it was removed.
  bool toggle(String cafeId) {
    final bool added;
    if (state.contains(cafeId)) {
      state = state.where((id) => id != cafeId).toList();
      added = false;
      if (!_loaded) {
        _mutatedBeforeLoad = true;
        _addedBeforeLoad.remove(cafeId);
        _removedBeforeLoad.add(cafeId);
      }
    } else {
      state = [...state, cafeId];
      added = true;
      if (!_loaded) {
        _mutatedBeforeLoad = true;
        _removedBeforeLoad.remove(cafeId);
        if (!_addedBeforeLoad.contains(cafeId)) {
          _addedBeforeLoad.add(cafeId);
        }
      }
    }

    if (_loaded) {
      final preferences = ref.read(savedCafesPreferencesProvider);
      if (preferences != null) {
        final key = _activeKey;
        final snapshot = List<String>.of(state);
        _enqueueWrite(() => preferences.setStringList(key, snapshot));
      }
    }
    return added;
  }

  /// Returns true if [cafeId] is currently bookmarked.
  bool isSaved(String cafeId) => state.contains(cafeId);

  /// Clear all saved cafes (e.g. on logout).
  void clear() {
    state = [];
    if (!_loaded) {
      _clearedBeforeLoad = true;
      _mutatedBeforeLoad = false;
      _addedBeforeLoad.clear();
      _removedBeforeLoad.clear();
    }
    final preferences = ref.read(savedCafesPreferencesProvider);
    if (preferences != null) {
      final key = _activeKey;
      _enqueueWrite(() => preferences.remove(key));
    }
  }
}
