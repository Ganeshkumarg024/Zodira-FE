import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/dashboard_model.dart' as dashboard_model;
import '../models/enhanced_profile.dart';
import '../services/api_service.dart';
import '../services/profile_service.dart';
import '../services/storage_service.dart';

class DashboardProvider with ChangeNotifier {
  dynamic
      _dashboardData; // Use dynamic to handle both old and new dashboard formats
  bool _isLoading = false;
  String? _error;
  String? _firestoreIndexLink;

  // Getters
  dynamic get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get firestoreIndexLink => _firestoreIndexLink;

  // Computed getters for easy access
  List<dynamic> get profiles => _dashboardData?.profiles ?? [];
  List<dynamic> get recentPredictions =>
      _dashboardData?.recentPredictions ?? [];
  List<dynamic> get recentMarriageMatches =>
      _dashboardData?.recentMarriageMatches ?? [];
  dynamic get summary => _dashboardData?.summary ?? {};

  // Load comprehensive dashboard data
  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('DashboardProvider: Loading dashboard data...');

      // Load dashboard data from new profile service
      final dashboard = await ProfileService.getDashboard();
      _dashboardData = dashboard;
      _firestoreIndexLink = null; // clear any previous index requirement notice
      print(
          'DashboardProvider: Dashboard data loaded successfully with ${dashboard.profiles.length} profiles');

      // Save to storage for offline access
      await _saveDashboardDataToStorage();

      // Load complete data for each profile
      await _loadCompleteProfileData();
    } catch (e) {
      final msg = e.toString();
      final link = _extractFirestoreIndexLink(msg);
      if (msg.contains('requires an index') && link != null) {
        _firestoreIndexLink = link;
        _error = 'Firestore index required. Open and create the index: $link';
        print('DashboardProvider: Firestore index required -> $link');
      } else {
        _error = 'Connection error: $e';
        print('DashboardProvider: Exception loading dashboard - $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add this to your DashboardProvider class
  Future<Map<String, dynamic>?> fetchFirebaseData(String profileId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(profileId)
          .collection('astrology_data')
          .doc('current_dasha')
          .get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error fetching Firebase data: $e');
      return null;
    }
  }

  // Load complete data for all profiles
  Future<void> _loadCompleteProfileData() async {
    try {
      if (_dashboardData == null) return;

      for (var profile in _dashboardData!.profiles) {
        try {
          // Load complete profile data in background
          final profileResponse =
              await ApiService.getProfileComplete(profile.id);
          if (profileResponse.success) {
            final enhancedProfile =
                EnhancedProfile.fromJson(profileResponse.data);

            // Save to storage
            await StorageService.saveCompleteProfileData(
              profileId: profile.id,
              profileData: profileResponse.data,
              chartData: enhancedProfile.astrologyChart,
              predictions: enhancedProfile.predictions,
              marriageMatches: enhancedProfile.marriageMatches,
            );
          }
        } catch (e) {
          print(
              'DashboardProvider: Error loading data for profile ${profile.id}: $e');
          // Continue with other profiles even if one fails
        }
      }

      print('DashboardProvider: Complete profile data loading finished');
    } catch (e) {
      print('DashboardProvider: Error in _loadCompleteProfileData: $e');
    }
  }

  // Save dashboard data to storage for offline access
  Future<void> _saveDashboardDataToStorage() async {
    try {
      if (_dashboardData != null) {
        // Store a single profile payload for downstream consumers (predictions)
        try {
          final profiles = _dashboardData?.profiles;
          if (profiles != null && profiles.isNotEmpty) {
            final first = profiles.first;
            // Expecting a model with toJson(); fallback to map if already a Map
            final profileMap = (first is Map<String, dynamic>)
                ? first
                : (first as dynamic).toJson();
            await StorageService.saveUserProfileData(profileMap);
          }
        } catch (e) {
          print('DashboardProvider: Failed preparing profile for cache: $e');
        }
      }
    } catch (e) {
      print('DashboardProvider: Error saving dashboard data to storage: $e');
    }
  }

  // Refresh dashboard data
  Future<void> refreshDashboard() async {
    await loadDashboard();
  }

  // Get profile by ID
  dynamic getProfileById(String profileId) {
    try {
      return _dashboardData?.profiles.firstWhere((p) => p.id == profileId);
    } catch (e) {
      return null;
    }
  }

  // Get enhanced profile data for a specific profile
  Future<EnhancedProfile?> getEnhancedProfile(String profileId) async {
    try {
      // Try to get from storage first
      final storedData = await StorageService.getCompleteProfileData(profileId);
      if (storedData != null) {
        return EnhancedProfile.fromJson(storedData['profile']);
      }

      // If not in storage, fetch from API
      final response = await ApiService.getProfileComplete(profileId);
      if (response.success) {
        return EnhancedProfile.fromJson(response.data);
      }

      return null;
    } catch (e) {
      print('DashboardProvider: Error getting enhanced profile: $e');
      return null;
    }
  }

  // Get predictions for a specific profile
  Future<List<dynamic>?> getProfilePredictions(String profileId) async {
    try {
      // Try to get from storage first
      final storedPredictions =
          await StorageService.getPredictionsData(profileId);
      if (storedPredictions != null) {
        return storedPredictions;
      }

      // If not in storage, fetch from API
      final response = await ApiService.getProfilePredictions(profileId);
      if (response.success) {
        return response.data as List<dynamic>;
      }

      return null;
    } catch (e) {
      print('DashboardProvider: Error getting profile predictions: $e');
      return null;
    }
  }

  // Get marriage matches for a specific profile
  Future<List<dynamic>?> getProfileMarriageMatches(String profileId) async {
    try {
      // Try to get from storage first
      final storedMatches =
          await StorageService.getMarriageMatchesData(profileId);
      if (storedMatches != null) {
        return storedMatches;
      }

      // If not in storage, fetch from API
      final response = await ApiService.getProfileMarriageMatches(profileId);
      if (response.success) {
        return response.data as List<dynamic>;
      }

      return null;
    } catch (e) {
      print('DashboardProvider: Error getting profile marriage matches: $e');
      return null;
    }
  }

  // Generate new prediction for a profile
  Future<dynamic?> generatePrediction(
      String profileId, String predictionType) async {
    try {
      final response =
          await ApiService.generatePrediction(profileId, predictionType);
      if (response.success) {
        // Refresh the profile's predictions
        await getProfilePredictions(profileId);
        notifyListeners();
        return response.data;
      }
      return null;
    } catch (e) {
      print('DashboardProvider: Error generating prediction: $e');
      return null;
    }
  }

  // Refresh predictions for a profile
  Future<bool> refreshProfilePredictions(String profileId) async {
    try {
      final response = await ApiService.refreshProfilePredictions(profileId);
      if (response.success) {
        // Refresh the profile's predictions
        await getProfilePredictions(profileId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('DashboardProvider: Error refreshing predictions: $e');
      return false;
    }
  }

  // Clear all dashboard data
  void clearDashboardData() {
    _dashboardData = null;
    _error = null;
    notifyListeners();
  }

  // Set loading state manually
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void setError(String error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  // Extract Firestore index creation link from backend error message
  String? _extractFirestoreIndexLink(String s) {
    try {
      final normalized = s.replaceAll('\n', ' ');
      final reg = RegExp(
          r'(https?:\/\/[^\s]+firestore\/indexes\?create_composite=[^\s]+)');
      final m = reg.firstMatch(normalized);
      return m?.group(1);
    } catch (_) {
      return null;
    }
  }
}
