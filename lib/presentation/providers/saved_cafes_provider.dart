/// Cafind — Saved Cafes Provider
/// ================================
/// In-memory store for bookmarked cafe IDs (TC-11, TC-12).
/// Can be wired to SharedPreferences for persistence in a future iteration.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────────────────────

final savedCafesProvider =
    NotifierProvider<SavedCafesNotifier, List<String>>(SavedCafesNotifier.new);

// ─────────────────────────────────────────────────────────────────────────────
// Notifier
// ─────────────────────────────────────────────────────────────────────────────

class SavedCafesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  /// Toggle bookmark state for [cafeId].
  /// Returns true if the cafe was added, false if it was removed.
  bool toggle(String cafeId) {
    if (state.contains(cafeId)) {
      state = state.where((id) => id != cafeId).toList();
      return false;
    } else {
      state = [...state, cafeId];
      return true;
    }
  }

  /// Returns true if [cafeId] is currently bookmarked.
  bool isSaved(String cafeId) => state.contains(cafeId);

  /// Clear all saved cafes (e.g. on logout).
  void clear() => state = [];
}
