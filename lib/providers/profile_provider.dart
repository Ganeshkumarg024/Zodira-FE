import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service.dart';
import '../config/constants.dart';
import '../models/user_profile.dart';
import '../models/person_profile.dart';
import '../models/enhanced_profile.dart';
import '../models/dashboard_model.dart';
import '../services/storage_service.dart';

class ProfileProvider with ChangeNotifier {
  UserProfile? _userProfile;
  List<UserPersonProfile> _personProfiles = [];

  // Getters
  UserProfile? get userProfile => _userProfile;
  List<UserPersonProfile> get personProfiles => _personProfiles;

  // Get User Info
  Future<Map<String, dynamic>?> getUserInfo(
      String userId, String accessToken) async {
    try {
      final response =
          await ApiService.getUserInfo(userId, accessToken: accessToken);
      if (response.success) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get Profile Status
  Future<Map<String, dynamic>?> getProfileStatus(
      String userId, String accessToken) async {
    try {
      final response =
          await ApiService.getUserStatus(userId, accessToken: accessToken);
      if (response.success) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Create Person Profile
  Future<Map<String, dynamic>> createPersonProfile(
      UserPersonProfile profile, String accessToken) async {
    developer.log('=== PROFILE CREATION START ===');
    // Avoid leaking tokens and substring errors; just log presence
    final hasToken = accessToken.isNotEmpty;
    developer.log('Access Token present: $hasToken');

    // Validate profile data before sending
    if (profile.name.trim().isEmpty) {
      developer.log('Validation failed: Name is required');
      return {'success': false, 'error': 'Name is required'};
    }
    if (profile.birthPlace.trim().isEmpty) {
      developer.log('Validation failed: Birth place is required');
      return {'success': false, 'error': 'Birth place is required'};
    }
    if (!['male', 'female', 'other'].contains(profile.gender)) {
      developer.log('Validation failed: Invalid gender - ${profile.gender}');
      return {'success': false, 'error': 'Invalid gender'};
    }
    // Validate birth_date format and not in future
    try {
      final birthDate = DateTime.parse(profile.birthDate);
      if (birthDate.isAfter(DateTime.now())) {
        developer.log(
            'Validation failed: Birth date is in future - ${profile.birthDate}');
        return {
          'success': false,
          'error': 'Birth date cannot be in the future'
        };
      }
    } catch (e) {
      developer.log(
          'Validation failed: Invalid birth date format - ${profile.birthDate}, error: $e');
      return {'success': false, 'error': 'Invalid birth date format'};
    }
    // Validate birth_time format
    final timeRegex = RegExp(r'^\d{2}:\d{2}:\d{2}$');
    if (!timeRegex.hasMatch(profile.birthTime)) {
      developer.log(
          'Validation failed: Invalid birth time format - ${profile.birthTime}');
      return {'success': false, 'error': 'Invalid birth time format'};
    }

    try {
      final requestData = profile.toJson();
      developer.log('Request Data: $requestData');
      developer
          .log('Sending POST request to: ${AppConstants.userProfilesEndpoint}');
      developer.log('Creating profile with data: $requestData',
          name: 'ProfileProvider');
      final response =
          await ApiService.createProfile(requestData, accessToken: accessToken);
      developer
          .log('Response Status: ${response.success ? 'SUCCESS' : 'FAILED'}');
      developer.log('Response Error: ${response.error}');
      developer.log('Response Data: ${response.data}');
      developer.log(
          'Profile creation response: success=${response.success}, error=${response.error}, data=${response.data}',
          name: 'ProfileProvider');
      if (response.success) {
        _personProfiles.add(UserPersonProfile.fromJson(response.data));
        notifyListeners();
        developer.log('=== PROFILE CREATION SUCCESS ===');
        return {'success': true};
      } else {
        // Check for 403 Forbidden - authentication issue
        final errorMessage = response.error ?? 'Unknown error';
        if (errorMessage.contains('403') ||
            errorMessage.contains('Not authorized') ||
            errorMessage.contains('Forbidden')) {
          developer.log('=== AUTHENTICATION ERROR DETECTED ===');
          developer
              .log('403 Forbidden received - token may be invalid or expired');
          developer.log(
              'Clearing stored authentication data and forcing re-authentication');

          // Clear authentication data
          const storage = FlutterSecureStorage();
          await storage.deleteAll();

          developer.log('=== PROFILE CREATION FAILED - AUTH REQUIRED ===');
          return {
            'success': false,
            'error': 'Authentication expired. Please log in again.',
            'auth_required': true
          };
        }

        developer.log('=== PROFILE CREATION FAILED ===');
        return {'success': false, 'error': errorMessage};
      }
    } catch (e) {
      developer.log('Exception during profile creation: $e');
      developer.log('Profile creation exception: $e', name: 'ProfileProvider');
      developer.log('=== PROFILE CREATION EXCEPTION ===');
      return {'success': false, 'error': 'Connection error'};
    }
  }

  // Get All Person Profiles (List User Profiles)
  Future<bool> getAllPersonProfiles(String accessToken) async {
    try {
      final response =
          await ApiService.getUserProfiles(accessToken: accessToken);
      if (response.success) {
        _personProfiles = (response.data as List)
            .map((data) => UserPersonProfile.fromJson(data))
            .toList();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Update Person Profile
  Future<bool> updatePersonProfile(
      UserPersonProfile profile, String accessToken) async {
    try {
      final response = await ApiService.putEndpoint(
          '${AppConstants.userProfilesEndpoint}/${profile.id}',
          profile.toJson(),
          accessToken: accessToken);
      if (response.success) {
        final index =
            _personProfiles.indexWhere((element) => element.id == profile.id);
        _personProfiles[index] = profile;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Delete Person Profile
  Future<bool> deletePersonProfile(String profileId, String accessToken) async {
    try {
      final response = await ApiService.deleteEndpoint(
          '${AppConstants.userProfilesEndpoint}/$profileId',
          accessToken: accessToken);
      if (response.success) {
        _personProfiles.removeWhere((element) => element.id == profileId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Enhanced Profile Methods

  // Generate astrology chart for a profile
  Future<EnhancedProfile?> generateProfileChart(String profileId) async {
    try {
      final response = await ApiService.generateProfileChart(profileId);
      if (response.success) {
        final enhancedProfile = EnhancedProfile.fromJson(response.data);
        // Update the profile in the list if it exists
        final index = _personProfiles.indexWhere((p) => p.id == profileId);
        if (index != -1) {
          _personProfiles[index] = _convertToPersonProfile(enhancedProfile);
          notifyListeners();
        }
        return enhancedProfile;
      }
      return null;
    } catch (e) {
      developer.log('Error generating profile chart: $e');
      return null;
    }
  }

  // Get complete profile with all data
  Future<EnhancedProfile?> getCompleteProfile(String profileId) async {
    try {
      final response = await ApiService.getProfileComplete(profileId);
      if (response.success) {
        final enhancedProfile = EnhancedProfile.fromJson(response.data);

        // Save to temporary storage for later use
        await StorageService.saveCompleteProfileData(
          profileId: profileId,
          profileData: response.data,
          chartData: enhancedProfile.astrologyChart,
          predictions: enhancedProfile.predictions,
          marriageMatches: enhancedProfile.marriageMatches,
        );

        return enhancedProfile;
      }
      return null;
    } catch (e) {
      developer.log('Error getting complete profile: $e');
      return null;
    }
  }

  // Get profile predictions
  Future<List<dynamic>?> getProfilePredictions(String profileId) async {
    try {
      final response = await ApiService.getProfilePredictions(profileId);
      if (response.success) {
        final predictions = response.data as List<dynamic>;
        // Save to temporary storage
        await StorageService.savePredictionsData(profileId, predictions);
        return predictions;
      }
      return null;
    } catch (e) {
      developer.log('Error getting profile predictions: $e');
      return null;
    }
  }

  // Generate specific prediction
  Future<dynamic?> generatePrediction(
      String profileId, String predictionType) async {
    try {
      final response =
          await ApiService.generatePrediction(profileId, predictionType);
      if (response.success) {
        final prediction = response.data;
        // Refresh predictions list
        await getProfilePredictions(profileId);
        return prediction;
      }
      return null;
    } catch (e) {
      developer.log('Error generating prediction: $e');
      return null;
    }
  }

  // Refresh all predictions for a profile
  Future<bool> refreshProfilePredictions(String profileId) async {
    try {
      final response = await ApiService.refreshProfilePredictions(profileId);
      if (response.success) {
        // Refresh predictions data
        await getProfilePredictions(profileId);
        return true;
      }
      return false;
    } catch (e) {
      developer.log('Error refreshing profile predictions: $e');
      return false;
    }
  }

  // Get dashboard data
  Future<DashboardData?> getDashboardData() async {
    try {
      final response = await ApiService.getDashboard();
      if (response.success) {
        return DashboardData.fromJson(response.data);
      }
      return null;
    } catch (e) {
      developer.log('Error getting dashboard data: $e');
      return null;
    }
  }

  // Helper method to convert EnhancedProfile to UserPersonProfile for compatibility
  UserPersonProfile _convertToPersonProfile(EnhancedProfile enhancedProfile) {
    return UserPersonProfile(
      id: enhancedProfile.id,
      userId: enhancedProfile.userId,
      name: enhancedProfile.name,
      birthDate: enhancedProfile.birthDate.toIso8601String().split('T')[0],
      birthTime: enhancedProfile.birthTime.hour.toString().padLeft(2, '0') +
          ':' +
          enhancedProfile.birthTime.minute.toString().padLeft(2, '0') +
          ':00',
      birthPlace: enhancedProfile.birthPlace,
      gender: enhancedProfile.gender,
      zodiacSign: enhancedProfile.zodiacSign,
      moonSign: enhancedProfile.moonSign,
      nakshatra: enhancedProfile.nakshatra,
    );
  }

  // Load all profiles with complete data
  Future<void> loadAllProfilesWithData() async {
    try {
      final profiles = await getAllPersonProfiles('');
      for (var profile in _personProfiles) {
        if (profile.id != null) {
          // Load complete data for each profile in background
          await getCompleteProfile(profile.id!);
        }
      }
      notifyListeners();
    } catch (e) {
      developer.log('Error loading profiles with data: $e');
    }
  }
}
