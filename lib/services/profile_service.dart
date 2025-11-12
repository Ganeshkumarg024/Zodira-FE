// ✅ NEW: Comprehensive Profile Management Service for Production Backend
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'auth_service.dart';
import '../config/constants.dart';

// UserInfo class for dashboard response
class UserInfo {
  final String id;
  final String displayName;
  final String identifier;
  final String? subscriptionType;
  final String? profileStatus;

  UserInfo({
    required this.id,
    required this.displayName,
    required this.identifier,
    this.subscriptionType,
    this.profileStatus,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? 'User',
      identifier: json['identifier']?.toString() ?? '',
      subscriptionType: json['subscription_type']?.toString(),
      profileStatus: json['profile_status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'identifier': identifier,
      'subscription_type': subscriptionType,
      'profile_status': profileStatus,
    };
  }
}

class ProfileCreateRequest {
  final String name;
  final String birthDate; // Format: YYYY-MM-DD
  final String birthTime; // Format: HH:MM:SS
  final String birthPlace;
  final String gender;

  ProfileCreateRequest({
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.gender,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birth_date': birthDate,
      'birth_time': birthTime,
      'birth_place': birthPlace,
      'gender': gender,
    };
  }
}

class ProfileResponse {
  final String id;
  final String name;
  final String birthDate;
  final String birthTime;
  final String birthPlace;
  final String gender;

  // ✅ NEW: Real astrology calculations
  final String? zodiacSign;
  final String? moonSign;
  final String? nakshatra;
  final String? ascendant;
  final String? varna;
  final String? guna;
  final String? element;
  final String? modality;

  // ✅ NEW: Technical metadata
  final String? astrologyCalculationMethod;
  final String? astrologyCalculatedAt;
  final Map<String, dynamic>? planetaryPositions;
  final Map<String, dynamic>? houses;
  final Map<String, dynamic>? chartData;

  // ✅ NEW: Enhanced data
  final String? relationship;
  final String? userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProfileResponse({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.gender,
    this.zodiacSign,
    this.moonSign,
    this.nakshatra,
    this.ascendant,
    this.varna,
    this.guna,
    this.element,
    this.modality,
    this.astrologyCalculationMethod,
    this.astrologyCalculatedAt,
    this.planetaryPositions,
    this.houses,
    this.chartData,
    this.relationship,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  // ✅ UPDATED: Handle both old and new field names
  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      birthDate:
          json['birth_date'] ?? json['birthDate'] ?? json['birth_date'] ?? '',
      birthTime:
          json['birth_time'] ?? json['birthTime'] ?? json['birth_time'] ?? '',
      birthPlace: json['birth_place'] ??
          json['birthPlace'] ??
          json['birth_place'] ??
          '',
      gender: json['gender'] ?? '',
      zodiacSign: json['zodiac_sign'],
      moonSign: json['moon_sign'],
      nakshatra: json['nakshatra'],
      ascendant: json['ascendant'],
      varna: json['varna'],
      guna: json['guna'],
      element: json['element'],
      modality: json['modality'],
      astrologyCalculationMethod: json['astrology_calculation_method'],
      astrologyCalculatedAt: json['astrology_calculated_at'],
      planetaryPositions: json['planetary_positions'],
      houses: json['houses'],
      chartData: json['chart_data'],
      relationship: json['relationship'],
      userId: json['user_id'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birth_date': birthDate,
      'birth_time': birthTime,
      'birth_place': birthPlace,
      'gender': gender,
      'zodiac_sign': zodiacSign,
      'moon_sign': moonSign,
      'nakshatra': nakshatra,
      'ascendant': ascendant,
      'varna': varna,
      'guna': guna,
      'element': element,
      'modality': modality,
      'astrology_calculation_method': astrologyCalculationMethod,
      'astrology_calculated_at': astrologyCalculatedAt,
      'planetary_positions': planetaryPositions,
      'houses': houses,
      'chart_data': chartData,
      'relationship': relationship,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper methods
  String get zodiacEmoji {
    switch (zodiacSign?.toLowerCase()) {
      case 'aries':
        return '♈';
      case 'taurus':
        return '♉';
      case 'gemini':
        return '♊';
      case 'cancer':
        return '♋';
      case 'leo':
        return '♌';
      case 'virgo':
        return '♍';
      case 'libra':
        return '♎';
      case 'scorpio':
        return '♏';
      case 'sagittarius':
        return '♐';
      case 'capricorn':
        return '♑';
      case 'aquarius':
        return '♒';
      case 'pisces':
        return '♓';
      default:
        return '⭐';
    }
  }

  bool get hasRealAstrologyData =>
      zodiacSign != null && moonSign != null && nakshatra != null;

  String get calculationStatus {
    if (astrologyCalculationMethod != null) {
      return '✅ Real $astrologyCalculationMethod Calculations';
    }
    return '⏳ Calculating Real Astrology...';
  }
}

class DashboardSummary {
  final int totalProfiles;
  final int totalPredictions;
  final int totalMarriageMatches;
  final String todayFortune;
  final double averageCompatibility;
  final String astrologyCalculationMethod;

  DashboardSummary({
    this.totalProfiles = 0,
    this.totalPredictions = 0,
    this.totalMarriageMatches = 0,
    this.todayFortune = '',
    this.averageCompatibility = 0.0,
    this.astrologyCalculationMethod = '',
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalProfiles: json['total_profiles'] ?? 0,
      totalPredictions: json['total_predictions'] ?? 0,
      totalMarriageMatches: json['total_marriage_matches'] ?? 0,
      todayFortune: json['today_fortune'] ?? '',
      averageCompatibility: (json['average_compatibility'] ?? 0.0).toDouble(),
      astrologyCalculationMethod: json['astrology_calculation_method'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_profiles': totalProfiles,
      'total_predictions': totalPredictions,
      'total_marriage_matches': totalMarriageMatches,
      'today_fortune': todayFortune,
      'average_compatibility': averageCompatibility,
      'astrology_calculation_method': astrologyCalculationMethod,
    };
  }
}

class DashboardResponse {
  final UserInfo userInfo;
  final List<ProfileResponse> profiles;
  final DashboardSummary summary;
  final List<Prediction> recentPredictions;
  final List<MarriageMatch> marriageMatches;
  final String generatedAt;
  final String astrologyCalculationMethod;

  DashboardResponse({
    required this.userInfo,
    required this.profiles,
    required this.summary,
    required this.recentPredictions,
    required this.marriageMatches,
    required this.generatedAt,
    required this.astrologyCalculationMethod,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    try {
      return DashboardResponse(
        userInfo: UserInfo.fromJson(json['user_info'] ?? {}),
        profiles: _safeParseProfiles(json['profiles']),
        summary: DashboardSummary.fromJson(json['summary'] ?? {}),
        recentPredictions: _safeParsePredictions(json['recent_predictions']),
        marriageMatches: _safeParseMarriageMatches(json['marriage_matches']),
        generatedAt: json['generated_at']?.toString() ?? '',
        astrologyCalculationMethod:
            json['astrology_calculation_method']?.toString() ?? '',
      );
    } catch (e) {
      print('Error parsing DashboardResponse JSON: $e');
      print('JSON data: $json');
      throw Exception('Failed to parse dashboard response: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user_info': userInfo.toJson(),
      'profiles': profiles.map((p) => p.toJson()).toList(),
      'summary': summary.toJson(),
      'recent_predictions': recentPredictions.map((p) => p.toJson()).toList(),
      'marriage_matches': marriageMatches.map((m) => m.toJson()).toList(),
      'generated_at': generatedAt,
      'astrology_calculation_method': astrologyCalculationMethod,
    };
  }

  // Safe parsing methods to handle malformed data
  static List<ProfileResponse> _safeParseProfiles(dynamic profilesData) {
    try {
      if (profilesData is List) {
        return profilesData
            .where((p) => p is Map<String, dynamic>)
            .map((p) => ProfileResponse.fromJson(p as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error parsing profiles: $e');
      return [];
    }
  }

  static List<Prediction> _safeParsePredictions(dynamic predictionsData) {
    try {
      if (predictionsData is List) {
        return predictionsData
            .where((p) => p is Map<String, dynamic>)
            .map((p) => Prediction.fromJson(p as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error parsing predictions: $e');
      return [];
    }
  }

  static List<MarriageMatch> _safeParseMarriageMatches(dynamic matchesData) {
    try {
      if (matchesData is List) {
        return matchesData
            .where((m) => m is Map<String, dynamic>)
            .map((m) => MarriageMatch.fromJson(m as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error parsing marriage matches: $e');
      return [];
    }
  }
}

// Placeholder classes for Prediction and MarriageMatch
class Prediction {
  final String id;
  final String predictionType;
  final String predictionText;
  final String profileId;
  final DateTime? createdAt;

  Prediction({
    required this.id,
    required this.predictionType,
    required this.predictionText,
    required this.profileId,
    this.createdAt,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] ?? '',
      predictionType: json['prediction_type'] ?? '',
      predictionText: json['prediction_text'] ?? '',
      profileId: json['profile_id'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'prediction_type': predictionType,
      'prediction_text': predictionText,
      'profile_id': profileId,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class MarriageMatch {
  final String id;
  final String mainProfileId;
  final String partnerProfileId;
  final double compatibilityScore;
  final String overallMatch;

  MarriageMatch({
    required this.id,
    required this.mainProfileId,
    required this.partnerProfileId,
    required this.compatibilityScore,
    required this.overallMatch,
  });

  factory MarriageMatch.fromJson(Map<String, dynamic> json) {
    return MarriageMatch(
      id: json['id'] ?? '',
      mainProfileId: json['main_profile_id'] ?? '',
      partnerProfileId: json['partner_profile_id'] ?? '',
      compatibilityScore: (json['compatibility_score'] ?? 0.0).toDouble(),
      overallMatch: json['overall_match'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'main_profile_id': mainProfileId,
      'partner_profile_id': partnerProfileId,
      'compatibility_score': compatibilityScore,
      'overall_match': overallMatch,
    };
  }
}

class ProfileService {
  // ✅ UPDATED: Create profile with real astrology calculations
  static Future<ProfileResponse> createProfile(
      ProfileCreateRequest profileData) async {
    final response = await ApiService.postEndpoint(
      AppConstants.userProfilesEndpoint,
      profileData.toJson(),
    );

    if (response.success && response.data != null) {
      final profile =
          ProfileResponse.fromJson(response.data as Map<String, dynamic>);

      // ✅ NEW: Real astrology data validation
      if (profile.zodiacSign == null || profile.moonSign == null) {
        print('Warning: Real astrology calculations not received from backend');
      }

      return profile;
    }
    throw Exception(response.error ?? 'Profile creation failed');
  }

  // ✅ UPDATED: Get all profiles with enhanced data
  static Future<List<ProfileResponse>> getProfiles() async {
    final response =
        await ApiService.getEndpoint(AppConstants.userProfilesEndpoint);

    if (response.success && response.data != null) {
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ProfileResponse.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception(response.error ?? 'Failed to get profiles');
  }

  // ✅ NEW: Comprehensive dashboard endpoint
  static Future<DashboardResponse> getDashboard() async {
    try {
      final response =
          await ApiService.getEndpoint(AppConstants.dashboardEndpoint);

      if (response.success && response.data != null) {
        // Validate that the response data is actually a Map
        if (response.data is Map<String, dynamic>) {
          return DashboardResponse.fromJson(
              response.data as Map<String, dynamic>);
        } else {
          print(
              'Dashboard API returned invalid data type: ${response.data.runtimeType}');
          throw Exception('Invalid dashboard data format received from server');
        }
      }

      // Handle specific error cases
      if (response.error != null) {
        print('Dashboard API error: ${response.error}');
        throw Exception(response.error);
      }

      throw Exception('Failed to get dashboard: Unknown error');
    } catch (e) {
      print('Dashboard service error: $e');
      // Re-throw with more context
      throw Exception('Dashboard service unavailable: $e');
    }
  }

  // ✅ NEW: Get specific profile with full details
  static Future<ProfileResponse> getProfile(String profileId) async {
    final response = await ApiService.getEndpoint(
        '${AppConstants.userInfoEndpoint}$profileId${AppConstants.completeProfileEndpoint}');

    if (response.success && response.data != null) {
      return ProfileResponse.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Failed to get profile');
  }

  // ✅ NEW: Update profile
  static Future<ProfileResponse> updateProfile(
      String profileId, ProfileCreateRequest profileData) async {
    final response = await ApiService.putEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId',
      profileData.toJson(),
    );

    if (response.success && response.data != null) {
      return ProfileResponse.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Failed to update profile');
  }

  // ✅ NEW: Delete profile
  static Future<void> deleteProfile(String profileId) async {
    final response = await ApiService.deleteEndpoint(
        '${AppConstants.userInfoEndpoint}$profileId');

    if (!response.success) {
      throw Exception(response.error ?? 'Failed to delete profile');
    }
  }

  // ✅ NEW: Generate astrology chart (SPEC endpoint)
  static Future<Map<String, dynamic>> generateChart(String profileId) async {
    final response = await ApiService.postEndpoint(
      '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.generateChartEndpoint}',
      {},
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to generate chart');
  }

  // ✅ NEW: Get profile predictions
  static Future<List<Prediction>> getProfilePredictions(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId${AppConstants.profilePredictionsEndpoint}',
    );

    if (response.success && response.data != null) {
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Prediction.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception(response.error ?? 'Failed to get predictions');
  }

  // ✅ NEW: Generate specific prediction
  static Future<Prediction> generatePrediction(
      String profileId, String predictionType) async {
    final response = await ApiService.postEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId${AppConstants.profilePredictionsEndpoint}/$predictionType',
      {},
    );

    if (response.success && response.data != null) {
      return Prediction.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Failed to generate prediction');
  }

  // ✅ NEW: Refresh all predictions for profile
  static Future<List<Prediction>> refreshPredictions(String profileId) async {
    final response = await ApiService.postEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId${AppConstants.refreshPredictionsEndpoint}',
      {},
    );

    if (response.success && response.data != null) {
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Prediction.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception(response.error ?? 'Failed to refresh predictions');
  }
}
