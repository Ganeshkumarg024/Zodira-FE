import 'package:flutter/material.dart';
import '../models/prediction_models.dart';
import '../services/astrology_service.dart';
import '../services/chatgpt_service.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

/// Provider for predictions functionality
class PredictionsProvider extends ChangeNotifier {
  final AstrologyService _astrologyService;

  PredictionsProvider(this._astrologyService);

  // State variables
  PredictionProfile? _currentProfile;
  PredictionType _activeTab = PredictionType.daily;
  List<DailyPrediction> _dailyPredictions = [];
  List<WeeklyPrediction> _weeklyPredictions = [];
  List<MonthlyPrediction> _monthlyPredictions = [];
  bool _isLoading = false;
  String? _error;
  bool _isProfileDropdownVisible = false;
  final Map<String, bool> _expandedCategories = {
    'general': false,
    'career': false,
    'health': false,
    'relationships': false,
    'spiritual': false,
  };

  // Getters
  PredictionProfile? get currentProfile => _currentProfile;
  PredictionType get activeTab => _activeTab;
  List<DailyPrediction> get dailyPredictions => _dailyPredictions;
  List<WeeklyPrediction> get weeklyPredictions => _weeklyPredictions;
  List<MonthlyPrediction> get monthlyPredictions => _monthlyPredictions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isProfileDropdownVisible => _isProfileDropdownVisible;
  Map<String, bool> get expandedCategories => _expandedCategories;

  // Setters
  void setActiveTab(PredictionType tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void setCurrentProfile(PredictionProfile profile) {
    _currentProfile = profile;
    notifyListeners();
  }

  void toggleProfileDropdown() {
    _isProfileDropdownVisible = !_isProfileDropdownVisible;
    notifyListeners();
  }

  void hideProfileDropdown() {
    _isProfileDropdownVisible = false;
    notifyListeners();
  }

  void toggleCategory(String category) {
    _expandedCategories[category] = !_expandedCategories[category]!;
    notifyListeners();
  }

  // API methods
  Future<void> loadPredictions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final profileData = await _getActiveProfileData();
      final profileId = _getActiveProfileId(profileData);

      // 1) Instant hydration from local cache (if present) so UI shows immediately
      try {
        final cached = await StorageService.getPredictionsData(profileId);
        if (cached != null && cached is List && cached.isNotEmpty) {
          // Map backend AI payloads to UI DailyPrediction model
          _dailyPredictions = cached
              .whereType<Map<String, dynamic>>()
              .map((j) => _mapToDaily(j))
              .toList();
          // Show cached immediately
          _isLoading = false;
          notifyListeners();
        }
      } catch (_) {
        // Ignore cache errors, proceed to network
      }

      // 2) Load fresh predictions in background and update lists
      final results = await Future.wait([
        _fetchDaily(profileId),
        _fetchWeekly(profileId),
        _fetchMonthly(profileId),
      ]);

      _dailyPredictions = results[0] as List<DailyPrediction>;
      _weeklyPredictions = results[1] as List<WeeklyPrediction>;
      _monthlyPredictions = results[2] as List<MonthlyPrediction>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _getActiveProfileData() async {
    // Prefer stored comprehensive profile data
    final stored = await StorageService.getUserProfileData();
    if (stored != null) return stored;

    // Fallback to current in-memory selection if available
    if (_currentProfile != null) {
      return {
        'name': _currentProfile!.name,
        'birthDate': _currentProfile!.birthDate.toIso8601String(),
        'birthTime': '10:30', // Fallback; update if time is tracked elsewhere
        'birthPlace': _currentProfile!.birthPlace,
        'zodiacSign': null,
      };
    }

    throw Exception('Profile data not found');
  }

  // Build body not required by SPEC POST; kept for backwards compatibility if server accepts profile echo.
  Map<String, dynamic> _buildSpecBody(
      Map<String, dynamic> profileData, String type) {
    return {
      'profile': {
        'name': profileData['name'] ?? profileData['display_name'] ?? '',
        'birthDate':
            profileData['birthDate'] ?? profileData['birth_date'] ?? '',
        'birthTime': _toHHmm(
            (profileData['birthTime'] ?? profileData['birth_time'] ?? '')
                .toString()),
        'birthPlace':
            profileData['birthPlace'] ?? profileData['birth_place'] ?? '',
        'zodiacSign':
            profileData['zodiacSign'] ?? profileData['zodiac_sign'] ?? '',
      },
      'type': type,
    };
  }

  String _getActiveProfileId(Map<String, dynamic> profileData) {
    final id = (profileData['id'] ??
            profileData['profile_id'] ??
            profileData['uid'] ??
            '')
        .toString();
    if (id.isEmpty) {
      throw Exception('Profile ID not found in stored profile payload');
    }
    return id;
  }

  String _toHHmm(String time) {
    if (time.isEmpty) return '10:30';
    return time.length >= 5 ? time.substring(0, 5) : time;
  }

  // Map backend AI prediction payloads into UI DailyPrediction model
  DailyPrediction _mapToDaily(Map<String, dynamic> j) {
    final String text =
        (j['prediction_text'] ?? j['text'] ?? j['description'] ?? '')
            .toString();
    final String mood = (j['moodIcon'] ?? '✨').toString();

    // Derive simple 0-100 numbers from confidence when possible
    int? energy;
    int? luck;
    final confidence = j['confidence'];
    if (confidence is num) {
      final v = (confidence * 100).clamp(0, 100).toInt();
      energy = v;
      luck = v;
    } else if (confidence is String) {
      final num? parsed = num.tryParse(confidence.replaceAll('%', ''));
      if (parsed != null) {
        final v = parsed.clamp(0, 100).toInt();
        energy = v;
        luck = v;
      }
    }

    return DailyPrediction(
      title: (j['title'] ?? 'Daily Guidance').toString(),
      subtitle: (j['subtitle'] ?? 'Today').toString(),
      description: text,
      moodIcon: mood,
      energyLevel: energy,
      luckFactor: luck,
    );
  }

  WeeklyPrediction _mapToWeekly(Map<String, dynamic> j) {
    final String text =
        (j['prediction_text'] ?? j['text'] ?? j['description'] ?? '')
            .toString();
    final String mood = (j['moodIcon'] ?? '✨').toString();

    int? energy;
    int? luck;
    final confidence = j['confidence'];
    if (confidence is num) {
      final v = (confidence * 100).clamp(0, 100).toInt();
      energy = v;
      luck = v;
    } else if (confidence is String) {
      final num? parsed = num.tryParse(confidence.replaceAll('%', ''));
      if (parsed != null) {
        final v = parsed.clamp(0, 100).toInt();
        energy = v;
        luck = v;
      }
    }

    return WeeklyPrediction(
      title: (j['title'] ?? 'Weekly Guidance').toString(),
      subtitle: (j['subtitle'] ?? 'This Week').toString(),
      description: text,
      moodIcon: mood,
      energyLevel: energy,
      luckFactor: luck,
    );
  }

  MonthlyPrediction _mapToMonthly(Map<String, dynamic> j) {
    final String text =
        (j['prediction_text'] ?? j['text'] ?? j['description'] ?? '')
            .toString();
    final String mood = (j['moodIcon'] ?? '✨').toString();

    int? energy;
    int? luck;
    final confidence = j['confidence'];
    if (confidence is num) {
      final v = (confidence * 100).clamp(0, 100).toInt();
      energy = v;
      luck = v;
    } else if (confidence is String) {
      final num? parsed = num.tryParse(confidence.replaceAll('%', ''));
      if (parsed != null) {
        final v = parsed.clamp(0, 100).toInt();
        energy = v;
        luck = v;
      }
    }

    return MonthlyPrediction(
      title: (j['title'] ?? 'Monthly Guidance').toString(),
      subtitle: (j['subtitle'] ?? 'This Month').toString(),
      description: text,
      moodIcon: mood,
      energyLevel: energy,
      luckFactor: luck,
    );
  }

  Future<List<DailyPrediction>> _fetchDaily(String profileId) async {
    // SPEC: POST /enhanced/profiles/{profile_id}/predictions/daily
    final endpoint =
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profilePredictionsEndpoint}/daily';
    final res = await ApiService.postEndpoint(endpoint, {}); // no body required

    // Parse primary response into raw map list
    List<Map<String, dynamic>> rawList = [];
    if (res.success && res.data != null) {
      final data = res.data;
      List<dynamic> arr;
      if (data is Map<String, dynamic> && data['predictions'] is List) {
        arr = data['predictions'] as List<dynamic>;
      } else if (data is List<dynamic>) {
        arr = data;
      } else if (data is Map<String, dynamic>) {
        arr = [data];
      } else {
        arr = [];
      }
      rawList = arr.whereType<Map<String, dynamic>>().toList();
    }

    // Fallback: use general predictions endpoint if empty
    if (rawList.isEmpty) {
      try {
        final alt = await AstrologyService.getPredictions(profileId, 'daily');
        rawList = alt.map((p) => p.toJson()).toList();
      } catch (_) {
        // ignore, keep empty
      }
    }

    // Persist latest daily predictions for this profile for instant UI hydration
    try {
      await StorageService.savePredictionsData(profileId, rawList);
    } catch (_) {}

    // Map to UI model
    return rawList.map((j) => _mapToDaily(j)).toList();
  }

  Future<List<WeeklyPrediction>> _fetchWeekly(String profileId) async {
    final endpoint =
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profilePredictionsEndpoint}/weekly';
    final res = await ApiService.postEndpoint(endpoint, {});
    if (!res.success || res.data == null) return [];

    final data = res.data;
    List<dynamic> arr;
    if (data is Map<String, dynamic> && data['predictions'] is List) {
      arr = data['predictions'] as List<dynamic>;
    } else if (data is List<dynamic>) {
      arr = data;
    } else if (data is Map<String, dynamic>) {
      arr = [data];
    } else {
      arr = [];
    }

    return arr
        .whereType<Map<String, dynamic>>()
        .map((j) => _mapToWeekly(j))
        .toList();
  }

  Future<List<MonthlyPrediction>> _fetchMonthly(String profileId) async {
    final endpoint =
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profilePredictionsEndpoint}/monthly';
    final res = await ApiService.postEndpoint(endpoint, {});
    if (!res.success || res.data == null) return [];

    final data = res.data;
    List<dynamic> arr;
    if (data is Map<String, dynamic> && data['predictions'] is List) {
      arr = data['predictions'] as List<dynamic>;
    } else if (data is List<dynamic>) {
      arr = data;
    } else if (data is Map<String, dynamic>) {
      arr = [data];
    } else {
      arr = [];
    }

    return arr
        .whereType<Map<String, dynamic>>()
        .map((j) => _mapToMonthly(j))
        .toList();
  }

  Future<void> saveCurrentPrediction() async {
    // Mock save functionality
    try {
      // In a real app, you'd get userId from auth provider
      const userId = 'current_user_id';
      // await _astrologyService.savePrediction(...);
      // For now, just show success
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Generate prediction using ChatGPT for specific profile
  Future<String?> generatePredictionForProfile(
      String profileId, String predictionType) async {
    try {
      // Get profile data from storage or API
      final profileData = await _getProfileData(profileId);
      if (profileData == null) {
        _error = 'Profile data not found';
        notifyListeners();
        return null;
      }

      // Generate prediction using ChatGPT service
      final prediction =
          await _generateChatGPTPrediction(profileData, predictionType);

      if (prediction != null) {
        // Add to appropriate prediction list
        switch (predictionType) {
          case 'daily':
            // Add to daily predictions
            break;
          case 'weekly':
            // Add to weekly predictions
            break;
          case 'monthly':
            // Add to monthly predictions
            break;
        }

        notifyListeners();
        return prediction;
      } else {
        _error = 'Failed to generate prediction';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> _getProfileData(String profileId) async {
    try {
      // Try to get profile data from storage first
      final profileData = await StorageService.getUserProfileData();

      if (profileData != null) {
        return profileData;
      }

      // If not in storage, return mock data for now
      // In a real implementation, this would fetch from the API
      return {
        'name': 'Test User',
        'birth_date': '1990-01-01',
        'birth_time': '10:30:00',
        'birth_place': 'Mumbai',
        'zodiac_sign': 'Capricorn',
      };
    } catch (e) {
      print('Error getting profile data: $e');
      return null;
    }
  }

  Future<String?> _generateChatGPTPrediction(
      Map<String, dynamic> profileData, String predictionType) async {
    try {
      // Use ChatGPT service to generate prediction
      final prediction = await ChatGPTService.generatePrediction(
        profileData: profileData,
        predictionType: predictionType,
        language: 'English',
      );

      return prediction;
    } catch (e) {
      print('Error generating ChatGPT prediction: $e');
      return 'Unable to generate prediction at this time.';
    }
  }

  // Utility methods
  String getActiveTabName() {
    switch (_activeTab) {
      case PredictionType.daily:
        return 'Daily';
      case PredictionType.weekly:
        return 'Weekly';
      case PredictionType.monthly:
        return 'Monthly';
    }
  }

  void reset() {
    _currentProfile = null;
    _dailyPredictions = [];
    _weeklyPredictions = [];
    _monthlyPredictions = [];
    _error = null;
    _isProfileDropdownVisible = false;
    _expandedCategories.updateAll((key, value) => false);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Auto-expand first category after loading
  void autoExpandFirstCategory() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      _expandedCategories['general'] = true;
      notifyListeners();
    });
  }
}
