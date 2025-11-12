import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _userProfileKey = 'user_profile_data';
  static const String _tempProfileKey = 'temp_profile_data';
  static const String _chartDataKey = 'chart_data';
  static const String _predictionsKey = 'predictions_data';
  static const String _marriageMatchesKey = 'marriage_matches_data';
  static const String _cachedMarriageMatchKey = 'cached_marriage_match';

  // Save user profile data temporarily for chart generation
  static Future<void> saveUserProfileData(
      Map<String, dynamic> profileData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = json.encode(profileData);
      await prefs.setString(_userProfileKey, profileJson);
      print('User profile data saved to temporary storage');
    } catch (e) {
      print('Error saving user profile data: $e');
    }
  }

  // Get user profile data from temporary storage
  static Future<Map<String, dynamic>?> getUserProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(_userProfileKey);
      if (profileJson != null) {
        return json.decode(profileJson);
      }
      return null;
    } catch (e) {
      print('Error getting user profile data: $e');
      return null;
    }
  }

  // Save temporary profile data for processing
  static Future<void> saveTempProfileData(
      Map<String, dynamic> profileData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = json.encode(profileData);
      await prefs.setString(_tempProfileKey, profileJson);
      print('Temporary profile data saved');
    } catch (e) {
      print('Error saving temporary profile data: $e');
    }
  }

  // Get temporary profile data
  static Future<Map<String, dynamic>?> getTempProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(_tempProfileKey);
      if (profileJson != null) {
        return json.decode(profileJson);
      }
      return null;
    } catch (e) {
      print('Error getting temporary profile data: $e');
      return null;
    }
  }

  // Save chart data temporarily
  static Future<void> saveChartData(
      String profileId, Map<String, dynamic> chartData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final chartKey = '$_chartDataKey\_$profileId';
      final chartJson = json.encode(chartData);
      await prefs.setString(chartKey, chartJson);
      print('Chart data saved for profile: $profileId');
    } catch (e) {
      print('Error saving chart data: $e');
    }
  }

  // Get chart data for a profile
  static Future<Map<String, dynamic>?> getChartData(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final chartKey = '$_chartDataKey\_$profileId';
      final chartJson = prefs.getString(chartKey);
      if (chartJson != null) {
        return json.decode(chartJson);
      }
      return null;
    } catch (e) {
      print('Error getting chart data: $e');
      return null;
    }
  }

  // Save predictions data temporarily
  static Future<void> savePredictionsData(
      String profileId, List<dynamic> predictions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final predictionsKey = '$_predictionsKey\_$profileId';
      final predictionsJson = json.encode(predictions);
      await prefs.setString(predictionsKey, predictionsJson);
      print('Predictions data saved for profile: $profileId');
    } catch (e) {
      print('Error saving predictions data: $e');
    }
  }

  // Get predictions data for a profile
  static Future<List<dynamic>?> getPredictionsData(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final predictionsKey = '$_predictionsKey\_$profileId';
      final predictionsJson = prefs.getString(predictionsKey);
      if (predictionsJson != null) {
        return json.decode(predictionsJson);
      }
      return null;
    } catch (e) {
      print('Error getting predictions data: $e');
      return null;
    }
  }

  // Save marriage matches data temporarily
  static Future<void> saveMarriageMatchesData(
      String profileId, List<dynamic> matches) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final matchesKey = '$_marriageMatchesKey\_$profileId';
      final matchesJson = json.encode(matches);
      await prefs.setString(matchesKey, matchesJson);
      print('Marriage matches data saved for profile: $profileId');
    } catch (e) {
      print('Error saving marriage matches data: $e');
    }
  }

  // Get marriage matches data for a profile
  static Future<List<dynamic>?> getMarriageMatchesData(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final matchesKey = '$_marriageMatchesKey\_$profileId';
      final matchesJson = prefs.getString(matchesKey);
      if (matchesJson != null) {
        return json.decode(matchesJson);
      }
      return null;
    } catch (e) {
      print('Error getting marriage matches data: $e');
      return null;
    }
  }

  // Save cached marriage match result (for offline access)
  static Future<void> saveCachedMarriageMatch(
      String matchId, Map<String, dynamic> matchData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachedMarriageMatchKey\_$matchId';
      final matchJson = json.encode({
        'data': matchData,
        'cached_at': DateTime.now().toIso8601String(),
      });
      await prefs.setString(cacheKey, matchJson);
      print('Marriage match cached: $matchId');
    } catch (e) {
      print('Error saving cached marriage match: $e');
    }
  }

  // Get cached marriage match result
  static Future<Map<String, dynamic>?> getCachedMarriageMatch(
      String matchId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachedMarriageMatchKey\_$matchId';
      final cachedJson = prefs.getString(cacheKey);
      if (cachedJson != null) {
        final cachedData = json.decode(cachedJson);
        // Check if cache is not too old (24 hours)
        final cachedAt = DateTime.parse(cachedData['cached_at']);
        final now = DateTime.now();
        final difference = now.difference(cachedAt).inHours;

        if (difference < 24) {
          print('Returning cached marriage match: $matchId');
          return cachedData['data'];
        } else {
          // Remove expired cache
          await prefs.remove(cacheKey);
          print('Expired cache removed: $matchId');
        }
      }
      return null;
    } catch (e) {
      print('Error getting cached marriage match: $e');
      return null;
    }
  }

  // Get all cached marriage match IDs
  static Future<List<String>> getCachedMarriageMatchIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final cachedIds = <String>[];

      for (final key in keys) {
        if (key.startsWith(_cachedMarriageMatchKey + '_')) {
          final matchId = key.replaceFirst(_cachedMarriageMatchKey + '_', '');
          cachedIds.add(matchId);
        }
      }

      return cachedIds;
    } catch (e) {
      print('Error getting cached marriage match IDs: $e');
      return [];
    }
  }

  // Clear expired cached marriage matches
  static Future<void> clearExpiredCachedMatches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final now = DateTime.now();

      for (final key in keys) {
        if (key.startsWith(_cachedMarriageMatchKey + '_')) {
          try {
            final cachedJson = prefs.getString(key);
            if (cachedJson != null) {
              final cachedData = json.decode(cachedJson);
              final cachedAt = DateTime.parse(cachedData['cached_at']);
              final difference = now.difference(cachedAt).inHours;

              if (difference >= 24) {
                await prefs.remove(key);
                print('Expired cached match removed: $key');
              }
            }
          } catch (e) {
            // Remove corrupted cache entries
            await prefs.remove(key);
          }
        }
      }
    } catch (e) {
      print('Error clearing expired cached matches: $e');
    }
  }

  // Clear all temporary data
  static Future<void> clearAllTempData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('All temporary data cleared');
    } catch (e) {
      print('Error clearing temporary data: $e');
    }
  }

  // Clear specific profile data
  static Future<void> clearProfileData(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Remove profile-specific keys
      await prefs.remove('$_chartDataKey\_$profileId');
      await prefs.remove('$_predictionsKey\_$profileId');
      await prefs.remove('$_marriageMatchesKey\_$profileId');

      print('Profile data cleared for profile: $profileId');
    } catch (e) {
      print('Error clearing profile data: $e');
    }
  }

  // Save complete profile data with all related information
  static Future<void> saveCompleteProfileData({
    required String profileId,
    required Map<String, dynamic> profileData,
    Map<String, dynamic>? chartData,
    List<dynamic>? predictions,
    List<dynamic>? marriageMatches,
  }) async {
    try {
      // Save basic profile data
      await saveUserProfileData(profileData);

      // Save additional data if provided
      if (chartData != null) {
        await saveChartData(profileId, chartData);
      }

      if (predictions != null) {
        await savePredictionsData(profileId, predictions);
      }

      if (marriageMatches != null) {
        await saveMarriageMatchesData(profileId, marriageMatches);
      }

      print('Complete profile data saved for profile: $profileId');
    } catch (e) {
      print('Error saving complete profile data: $e');
    }
  }

  // Get complete profile data
  static Future<Map<String, dynamic>?> getCompleteProfileData(
      String profileId) async {
    try {
      final profileData = await getUserProfileData();
      final chartData = await getChartData(profileId);
      final predictions = await getPredictionsData(profileId);
      final marriageMatches = await getMarriageMatchesData(profileId);

      if (profileData != null) {
        return {
          'profile': profileData,
          'chart': chartData,
          'predictions': predictions,
          'marriage_matches': marriageMatches,
        };
      }

      return null;
    } catch (e) {
      print('Error getting complete profile data: $e');
      return null;
    }
  }
}
