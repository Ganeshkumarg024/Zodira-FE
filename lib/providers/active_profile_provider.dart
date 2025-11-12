import 'package:flutter/material.dart';
import '../services/cache_service.dart';

/// Central source of truth for the currently active profile across the app.
/// - Holds the active profile id and an optional lightweight snapshot (name, avatar etc.)
/// - Notifies listeners when the active profile changes
/// - Exposes read-only getters for consumers to avoid accidental mutation
class ActiveProfileProvider extends ChangeNotifier {
  String? _activeProfileId;
  Map<String, dynamic>? _activeProfileSnapshot;

  String? get activeProfileId => _activeProfileId;
  Map<String, dynamic>? get activeProfileSnapshot => _activeProfileSnapshot;

  bool get hasActiveProfile =>
      _activeProfileId != null && _activeProfileId!.isNotEmpty;

  /// Set the active profile by id and an optional snapshot map containing
  /// fields such as: { "id": "...", "name": "...", "profilePicUrl": "...", ... }
  /// Consumers should pass the latest known values here. This provider does not fetch.
  void setActiveProfile({
    required String id,
    Map<String, dynamic>? snapshot,
    bool notify = true,
  }) {
    final changed = _activeProfileId != id ||
        (_activeProfileSnapshot ?? const {}) !=
            (snapshot ?? _activeProfileSnapshot ?? const {});
    _activeProfileId = id;
    // Preserve a minimal consistent shape
    _activeProfileSnapshot = {
      'id': id,
      ...?(snapshot ?? _activeProfileSnapshot),
    };

    // Persist to SharedPreferences via CacheService for app restarts
    try {
      CacheService.set('active_profile_id', id);
      CacheService.set('active_profile_snapshot', _activeProfileSnapshot);
    } catch (_) {}

    if (changed && notify) {
      notifyListeners();
    }
  }

  /// Update only the snapshot (e.g., after profile was edited) without changing id
  void updateSnapshot(Map<String, dynamic> snapshot, {bool notify = true}) {
    if (!hasActiveProfile) return;
    final newSnap = {
      'id': _activeProfileId,
      ...?_activeProfileSnapshot,
      ...snapshot,
    };
    final changed =
        newSnap.toString() != (_activeProfileSnapshot ?? {}).toString();
    _activeProfileSnapshot = newSnap;

    // Persist updated snapshot
    try {
      CacheService.set('active_profile_snapshot', _activeProfileSnapshot);
    } catch (_) {}

    if (changed && notify) {
      notifyListeners();
    }
  }

  /// Clear active profile (rare)
  void clear() {
    _activeProfileId = null;
    _activeProfileSnapshot = null;
    try {
      CacheService.remove('active_profile_id');
      CacheService.remove('active_profile_snapshot');
    } catch (_) {}
    notifyListeners();
  }

  /// Restore active profile from cache on app start
  void restoreFromCache() {
    try {
      final cachedId = CacheService.get('active_profile_id') as String?;
      final cachedSnap =
          CacheService.get('active_profile_snapshot') as Map<String, dynamic>?;
      if (cachedId != null && cachedId.isNotEmpty) {
        _activeProfileId = cachedId;
        _activeProfileSnapshot = cachedSnap ?? {'id': cachedId};
        notifyListeners();
      }
    } catch (_) {}
  }
}
