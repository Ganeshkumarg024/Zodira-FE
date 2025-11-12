// ✅ NEW: Comprehensive Caching Service for Performance Optimization
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheData {
  final dynamic data;
  final DateTime timestamp;
  final Duration? expiry;

  CacheData({
    required this.data,
    required this.timestamp,
    this.expiry,
  });

  bool get isValid {
    if (expiry == null) return true;
    return DateTime.now().difference(timestamp) < expiry!;
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'expiry': expiry?.inSeconds,
    };
  }

  factory CacheData.fromJson(Map<String, dynamic> json) {
    return CacheData(
      data: json['data'],
      timestamp: DateTime.parse(json['timestamp']),
      expiry: json['expiry'] != null ? Duration(seconds: json['expiry']) : null,
    );
  }
}

class CacheService {
  static const String _cachePrefix = 'zodira_cache_';
  static late SharedPreferences _prefs;
  static final Map<String, CacheData> _memoryCache = {};

  // ✅ NEW: Initialize cache service
  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ✅ NEW: Set cache with optional expiry
  static Future<void> set(String key, dynamic data, {Duration? expiry}) async {
    final cacheKey = '$_cachePrefix$key';
    final cacheData = CacheData(
      data: data,
      timestamp: DateTime.now(),
      expiry: expiry,
    );

    // Store in memory cache
    _memoryCache[cacheKey] = cacheData;

    // Store in persistent cache
    try {
      await _prefs.setString(cacheKey, jsonEncode(cacheData.toJson()));
    } catch (e) {
      print('Failed to store cache persistently: $e');
      // Continue without persistent cache
    }
  }

  // ✅ NEW: Get cache data
  static dynamic get(String key) {
    final cacheKey = '$_cachePrefix$key';

    // Check memory cache first
    if (_memoryCache.containsKey(cacheKey)) {
      final cacheData = _memoryCache[cacheKey]!;
      if (cacheData.isValid) {
        return cacheData.data;
      } else {
        // Remove expired data from memory cache
        _memoryCache.remove(cacheKey);
      }
    }

    // Check persistent cache
    try {
      final cached = _prefs.getString(cacheKey);
      if (cached != null) {
        final cacheData = CacheData.fromJson(jsonDecode(cached));
        if (cacheData.isValid) {
          // Restore to memory cache
          _memoryCache[cacheKey] = cacheData;
          return cacheData.data;
        } else {
          // Remove expired data from persistent cache
          _prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      print('Failed to retrieve cache: $e');
    }

    return null;
  }

  // ✅ NEW: Check if cache exists and is valid
  static bool has(String key) {
    final cacheKey = '$_cachePrefix$key';

    // Check memory cache
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!.isValid;
    }

    // Check persistent cache
    try {
      final cached = _prefs.getString(cacheKey);
      if (cached != null) {
        final cacheData = CacheData.fromJson(jsonDecode(cached));
        return cacheData.isValid;
      }
    } catch (e) {
      print('Failed to check cache: $e');
    }

    return false;
  }

  // ✅ NEW: Remove specific cache entry
  static Future<void> remove(String key) async {
    final cacheKey = '$_cachePrefix$key';

    // Remove from memory cache
    _memoryCache.remove(cacheKey);

    // Remove from persistent cache
    try {
      await _prefs.remove(cacheKey);
    } catch (e) {
      print('Failed to remove cache: $e');
    }
  }

  // ✅ NEW: Clear all cache
  static Future<void> clear() async {
    // Clear memory cache
    _memoryCache.clear();

    // Clear persistent cache
    try {
      final keys =
          _prefs.getKeys().where((key) => key.startsWith(_cachePrefix));
      for (final key in keys) {
        await _prefs.remove(key);
      }
    } catch (e) {
      print('Failed to clear cache: $e');
    }
  }

  // ✅ NEW: Get cache statistics
  static Map<String, dynamic> getStats() {
    final memoryCount = _memoryCache.length;
    final persistentCount =
        _prefs.getKeys().where((key) => key.startsWith(_cachePrefix)).length;

    return {
      'memory_cache_count': memoryCount,
      'persistent_cache_count': persistentCount,
      'total_cache_size': memoryCount + persistentCount,
    };
  }

  // ✅ NEW: Cache with specific durations for different data types
  static Future<void> setProfileData(String profileId, dynamic data) async {
    await set('profile_$profileId', data, expiry: const Duration(hours: 24));
  }

  static dynamic getProfileData(String profileId) {
    return get('profile_$profileId');
  }

  static Future<void> setDashboardData(dynamic data) async {
    await set('dashboard', data, expiry: const Duration(hours: 6));
  }

  static dynamic getDashboardData() {
    return get('dashboard');
  }

  static Future<void> setPredictions(String profileId, dynamic data) async {
    await set('predictions_$profileId', data,
        expiry: const Duration(hours: 12));
  }

  static dynamic getPredictions(String profileId) {
    return get('predictions_$profileId');
  }

  static Future<void> setMarriageMatches(String profileId, dynamic data) async {
    await set('marriage_matches_$profileId', data,
        expiry: const Duration(hours: 48));
  }

  static dynamic getMarriageMatches(String profileId) {
    return get('marriage_matches_$profileId');
  }

  static Future<void> setAstrologyChart(String profileId, dynamic data) async {
    await set('chart_$profileId', data, expiry: const Duration(days: 7));
  }

  static dynamic getAstrologyChart(String profileId) {
    return get('chart_$profileId');
  }

  // ✅ NEW: Cache user session data
  static Future<void> setUserSession(dynamic data) async {
    await set('user_session', data, expiry: const Duration(days: 30));
  }

  static dynamic getUserSession() {
    return get('user_session');
  }

  // ✅ NEW: Cache AI predictions with shorter expiry
  static Future<void> setAiPredictions(
      String profileId, String type, dynamic data) async {
    await set('ai_predictions_${profileId}_$type', data,
        expiry: const Duration(hours: 6));
  }

  static dynamic getAiPredictions(String profileId, String type) {
    return get('ai_predictions_${profileId}_$type');
  }

  // ✅ NEW: Background cache cleanup
  static Future<void> cleanup() async {
    final now = DateTime.now();

    // Clean memory cache
    _memoryCache.removeWhere((key, cacheData) {
      return !cacheData.isValid;
    });

    // Clean persistent cache
    try {
      final keys =
          _prefs.getKeys().where((key) => key.startsWith(_cachePrefix));
      for (final key in keys) {
        final cached = _prefs.getString(key);
        if (cached != null) {
          try {
            final cacheData = CacheData.fromJson(jsonDecode(cached));
            if (!cacheData.isValid) {
              await _prefs.remove(key);
            }
          } catch (e) {
            // Remove corrupted cache entries
            await _prefs.remove(key);
          }
        }
      }
    } catch (e) {
      print('Cache cleanup failed: $e');
    }
  }

  // ✅ NEW: Preload critical data
  static Future<void> preloadCriticalData() async {
    // This method can be called during app initialization
    // to preload frequently accessed data
    print('Cache service initialized and ready');
  }
}
