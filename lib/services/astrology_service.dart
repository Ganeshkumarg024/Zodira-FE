// ✅ NEW: Comprehensive AI & Astrology Integration Service
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/marriage_matching_models.dart';
import '../models/user_profile.dart';
import '../models/enhanced_profile.dart';
import 'api_service.dart';
import 'profile_service.dart';
import '../config/constants.dart';
import 'storage_service.dart';
import 'free_astrology_api.dart';
import '../config/env_config.dart';

import '../models/extended_dashboard.dart';

class MarriageMatchResponse {
  final String id;
  final String mainProfileId;
  final String partnerProfileId;
  final double compatibilityScore;
  final String overallMatch;
  final Map<String, dynamic> gunaBreakdown;
  final Map<String, dynamic> doshaAnalysis;
  final List<String> recommendations;
  final String astrologyCalculationMethod;
  final DateTime? createdAt;

  MarriageMatchResponse({
    required this.id,
    required this.mainProfileId,
    required this.partnerProfileId,
    required this.compatibilityScore,
    required this.overallMatch,
    required this.gunaBreakdown,
    required this.doshaAnalysis,
    required this.recommendations,
    required this.astrologyCalculationMethod,
    this.createdAt,
  });

  factory MarriageMatchResponse.fromJson(Map<String, dynamic> json) {
    return MarriageMatchResponse(
      id: json['id'] ?? '',
      mainProfileId: json['main_profile_id'] ?? '',
      partnerProfileId: json['partner_profile_id'] ?? '',
      compatibilityScore: (json['compatibility_score'] ?? 0.0).toDouble(),
      overallMatch: json['overall_match'] ?? '',
      gunaBreakdown: json['guna_breakdown'] ?? {},
      doshaAnalysis: json['dosha_analysis'] ?? {},
      recommendations: (json['recommendations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      astrologyCalculationMethod: json['astrology_calculation_method'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}

class AstrologyService {
  // ✅ NEW: Real marriage compatibility analysis
  static Future<MarriageMatchResponse> analyzeMarriageCompatibility(
    String mainProfileId,
    ProfileCreateRequest partnerData,
  ) async {
    // Create partner profile first
    final partnerProfile = await ProfileService.createProfile(partnerData);

    // Get real AI + traditional compatibility analysis
    final response = await ApiService.postEndpoint(
      AppConstants.marriageMatchingGenerateEndpoint,
      {
        'main_profile_id': mainProfileId,
        'partner_profile_id': partnerProfile.id,
      },
    );

    if (response.success && response.data != null) {
      return MarriageMatchResponse.fromJson(
          response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Marriage compatibility analysis failed');
  }

  // ✅ UPDATED: Predictions via SPEC endpoints
  // Use Enhanced API: POST /enhanced/profiles/{profile_id}/predictions/{prediction_type}
  static Future<List<Prediction>> getPredictions(
    String profileId,
    String predictionType, // 'daily' | 'weekly' | 'monthly'
  ) async {
    final response =
        await ApiService.generatePrediction(profileId, predictionType);

    if (response.success && response.data != null) {
      final data = response.data;
      // Accept: { predictions: [...] } | [...] | { singlePrediction }
      List<dynamic> arr;
      if (data is Map<String, dynamic> && data['predictions'] is List) {
        arr = data['predictions'] as List<dynamic>;
      } else if (data is List<dynamic>) {
        arr = data;
      } else if (data is Map<String, dynamic>) {
        arr = [data];
      } else {
        arr = const [];
      }

      return arr
          .whereType<Map<String, dynamic>>()
          .map((json) => Prediction.fromJson(json))
          .toList();
    }
    throw Exception(response.error ?? 'Failed to get predictions');
  }

  // ✅ NEW: Generate comprehensive astrology chart
  static Future<Map<String, dynamic>> generateAstrologyChart(
      String profileId) async {
    final response = await ApiService.postEndpoint(
      '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.generateChartEndpoint}',
      {},
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to generate astrology chart');
  }

  // ✅ NEW: Get planetary positions
  static Future<Map<String, dynamic>> getPlanetaryPositions(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId/planetary-positions',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get planetary positions');
  }

  // ✅ NEW: Get house positions
  static Future<Map<String, dynamic>> getHousePositions(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId/house-positions',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get house positions');
  }

  // ✅ NEW: Get detailed dosha analysis
  static Future<Map<String, dynamic>> getDoshaAnalysis(String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId/dosha-analysis',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get dosha analysis');
  }

  // ✅ NEW: Get nakshatra details
  static Future<Map<String, dynamic>> getNakshatraDetails(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.userInfoEndpoint}$profileId/nakshatra-details',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get nakshatra details');
  }

  // ✅ NEW: Get compatibility with multiple profiles
  static Future<List<MarriageMatchResponse>> getMultipleCompatibility(
    String mainProfileId,
    List<ProfileCreateRequest> partnerProfiles,
  ) async {
    final List<MarriageMatchResponse> results = [];

    for (final partnerData in partnerProfiles) {
      try {
        final match =
            await analyzeMarriageCompatibility(mainProfileId, partnerData);
        results.add(match);
      } catch (e) {
        print('Failed to analyze compatibility with one partner: $e');
        // Continue with other partners
      }
    }

    return results;
  }

  // ✅ NEW: Get AI-powered insights
  static Future<Map<String, dynamic>> getAiInsights(String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/ai-insights',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get AI insights');
  }

  // ✅ NEW: Get personalized recommendations
  static Future<List<String>> getPersonalizedRecommendations(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/recommendations',
    );

    if (response.success && response.data != null) {
      try {
        // Handle both single object and list responses
        List<dynamic> data;
        if (response.data is List<dynamic>) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map<String, dynamic>) {
          // If single recommendation object, wrap it in a list
          data = [response.data];
        } else {
          throw Exception('Invalid response format: expected List or Map');
        }

        return data.map((e) => e.toString()).toList();
      } catch (e) {
        print('Error parsing recommendations response: $e');
        throw Exception('Failed to parse recommendations: $e');
      }
    }
    throw Exception(response.error ?? 'Failed to get recommendations');
  }

  // ✅ NEW: Get transits and current planetary influences
  static Future<Map<String, dynamic>> getCurrentTransits(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/current-transits',
    );

    if (response.success && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception(response.error ?? 'Failed to get current transits');
  }

  // ✅ NEW: Get yearly predictions
  static Future<List<Prediction>> getYearlyPredictions(
      String profileId, int year) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/yearly-predictions/$year',
    );

    if (response.success && response.data != null) {
      try {
        // Handle both single object and list responses
        List<dynamic> data;
        if (response.data is List<dynamic>) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map<String, dynamic>) {
          // If single prediction object, wrap it in a list
          data = [response.data];
        } else {
          throw Exception('Invalid response format: expected List or Map');
        }

        return data
            .map((json) => Prediction.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('Error parsing yearly predictions response: $e');
        throw Exception('Failed to parse yearly predictions: $e');
      }
    }
    throw Exception(response.error ?? 'Failed to get yearly predictions');
  }

  // ✅ NEW: Get monthly predictions
  static Future<List<Prediction>> getMonthlyPredictions(
      String profileId, int year, int month) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/monthly-predictions/$year/$month',
    );

    if (response.success && response.data != null) {
      try {
        // Handle both single object and list responses
        List<dynamic> data;
        if (response.data is List<dynamic>) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map<String, dynamic>) {
          // If single prediction object, wrap it in a list
          data = [response.data];
        } else {
          throw Exception('Invalid response format: expected List or Map');
        }

        return data
            .map((json) => Prediction.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('Error parsing monthly predictions response: $e');
        throw Exception('Failed to parse monthly predictions: $e');
      }
    }
    throw Exception(response.error ?? 'Failed to get monthly predictions');
  }

  // ✅ NEW: Get gemstone recommendations
  static Future<List<String>> getGemstoneRecommendations(
      String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/gemstone-recommendations',
    );

    if (response.success && response.data != null) {
      try {
        // Handle both single object and list responses
        List<dynamic> data;
        if (response.data is List<dynamic>) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map<String, dynamic>) {
          // If single recommendation object, wrap it in a list
          data = [response.data];
        } else {
          throw Exception('Invalid response format: expected List or Map');
        }

        return data.map((e) => e.toString()).toList();
      } catch (e) {
        print('Error parsing gemstone recommendations response: $e');
        throw Exception('Failed to parse gemstone recommendations: $e');
      }
    }
    throw Exception(response.error ?? 'Failed to get gemstone recommendations');
  }

  // ✅ NEW: Get mantra recommendations
  static Future<List<String>> getMantraRecommendations(String profileId) async {
    final response = await ApiService.getEndpoint(
      '${AppConstants.aiPredictionsEndpoint}/$profileId/mantra-recommendations',
    );

    if (response.success && response.data != null) {
      try {
        // Handle both single object and list responses
        List<dynamic> data;
        if (response.data is List<dynamic>) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map<String, dynamic>) {
          // If single recommendation object, wrap it in a list
          data = [response.data];
        } else {
          throw Exception('Invalid response format: expected List or Map');
        }

        return data.map((e) => e.toString()).toList();
      } catch (e) {
        print('Error parsing mantra recommendations response: $e');
        throw Exception('Failed to parse mantra recommendations: $e');
      }
    }
    throw Exception(response.error ?? 'Failed to get mantra recommendations');
  }

  // ✅ NEW: FreeAstrologyAPI planets wrapper (strict schema)
  static Future<Map<String, dynamic>> getPlanetsFromFreeApi({
    required String date, // YYYY-MM-DD
    required String time, // HH:MM[:SS]
    required double latitude,
    required double longitude,
    required dynamic timezone, // IANA name or numeric
  }) async {
    if (!EnvConfig.enableFreeAstrologyApi) {
      throw Exception('FreeAstrologyAPI not configured');
    }
    return await FreeAstrologyApi.fetchPlanets(
      date: date,
      time: time,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
  }

  /// Build exact request payload for astrology chart generation using profile data.
  /// Returns null when required fields cannot be derived safely.
  /// Expected shape:
  /// {
  ///   "year": 2022, "month": 8, "date": 11,
  ///   "hours": 6, "minutes": 0, "seconds": 0,
  ///   "latitude": 17.38333, "longitude": 78.4666,
  ///   "timezone": 5.5,
  ///   "settings": { "observation_point": "topocentric", "ayanamsha": "lahiri" }
  /// }
  static Map<String, dynamic>? buildChartRequestPayloadFromProfile(
      dynamic profile) {
    try {
      if (profile is! Map) return null;
      final Map<String, dynamic> p = Map<String, dynamic>.from(profile as Map);

      String? _firstNonEmptyStr(List keys) {
        for (final k in keys) {
          final v = (k is List)
              ? (p[k[0]] is Map ? (p[k[0]] as Map)[k[1]] : null)
              : p[k];
          if (v != null && v.toString().trim().isNotEmpty) {
            return v.toString().trim();
          }
        }
        return null;
      }

      double? _tryDouble(dynamic v) {
        if (v == null) return null;
        if (v is num) return v.toDouble();
        return double.tryParse(v.toString());
      }

      int? _tryInt(dynamic v) {
        if (v == null) return null;
        if (v is int) return v;
        return int.tryParse(v.toString());
      }

      Map<String, int>? _parseTimeParts(String s) {
        // Accept "HH:mm", "HH:mm:ss", optionally with AM/PM
        final src = s.trim();
        final ampmMatch = RegExp(r'\s*(AM|PM)$', caseSensitive: false);
        final hasAmPm = ampmMatch.hasMatch(src);
        final parts = src
            .replaceAll(RegExp(r'\s*(AM|PM)$', caseSensitive: false), '')
            .split(':');
        if (parts.length < 2) return null;
        int h = int.tryParse(parts[0]) ?? 0;
        int m = int.tryParse(parts[1]) ?? 0;
        int sec = parts.length >= 3 ? (int.tryParse(parts[2]) ?? 0) : 0;
        if (hasAmPm) {
          final ampm = ampmMatch.firstMatch(src)!.group(1)!.toUpperCase();
          if (ampm == 'AM') {
            if (h == 12) h = 0;
          } else {
            if (h < 12) h += 12;
          }
        }
        h = h.clamp(0, 23);
        m = m.clamp(0, 59);
        sec = sec.clamp(0, 59);
        return {'hour': h, 'minute': m, 'seconds': sec};
      }

      // Try discrete DOB and TOB fields
      final dobStr = _firstNonEmptyStr(
          ['dob', 'date_of_birth', 'birth_date', 'birthdate', 'DoB']);
      final tobStr =
          _firstNonEmptyStr(['tob', 'time_of_birth', 'birth_time', 'ToB']);

      // Fallback: combined datetime
      final combinedStr = _firstNonEmptyStr([
        'birth_datetime',
        'datetime_of_birth',
        'birthDateTime',
        'dt_of_birth'
      ]);

      int? year, month, date;
      int hours = 0, minutes = 0, seconds = 0;

      // Parse date
      DateTime? parsedDate;
      if (dobStr != null) {
        // Accept ISO yyyy-MM-dd; otherwise attempt DateTime.parse
        parsedDate = DateTime.tryParse(dobStr);
        if (parsedDate == null) {
          // Try dd/MM/yyyy
          final m =
              RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(dobStr);
          if (m != null) {
            final d = int.parse(m.group(1)!);
            final mo = int.parse(m.group(2)!);
            final y = int.parse(m.group(3)!);
            parsedDate = DateTime(y, mo, d);
          }
        }
      }
      if (parsedDate == null && combinedStr != null) {
        parsedDate = DateTime.tryParse(combinedStr);
      }
      if (parsedDate == null) {
        // If profile stores discrete year/month/date
        year = _tryInt(_firstNonEmptyStr(['birth_year', 'year']));
        month = _tryInt(_firstNonEmptyStr(['birth_month', 'month']));
        date = _tryInt(_firstNonEmptyStr(['birth_day', 'day', 'date']));
      } else {
        year = parsedDate.year;
        month = parsedDate.month;
        date = parsedDate.day;
      }

      // Parse time
      Map<String, int>? timeParts;
      if (tobStr != null) {
        timeParts = _parseTimeParts(tobStr);
      } else if (combinedStr != null) {
        final dt = DateTime.tryParse(combinedStr);
        if (dt != null) {
          timeParts = {
            'hour': dt.hour,
            'minute': dt.minute,
            'seconds': dt.second
          };
        }
      }
      if (timeParts != null) {
        hours = timeParts['hour'] ?? 0;
        minutes = timeParts['minute'] ?? 0;
        seconds = timeParts['seconds'] ?? 0;
      }

      // Coordinates
      final lat = _tryDouble(_firstNonEmptyStr([
        'latitude',
        'lat',
        ['birth_location', 'lat'],
        ['location', 'lat']
      ]));
      final lon = _tryDouble(_firstNonEmptyStr([
        'longitude',
        'lng',
        'long',
        ['birth_location', 'lng'],
        ['location', 'lng'],
        ['birth_location', 'long']
      ]));

      // Timezone (could be IANA name, +/-HH:MM, or numeric)
      final tzRaw =
          _firstNonEmptyStr(['timezone', 'tz', 'time_zone']) ?? 'Asia/Kolkata';
      final tzDouble = FreeAstrologyApi.parseTimezoneToDouble(tzRaw);

      // Validate requireds
      if (year == null || month == null || date == null) return null;
      if (lat == null || lon == null) return null;

      final payload = <String, dynamic>{
        'year': year,
        'month': month,
        'date': date,
        'hours': hours,
        'minutes': minutes,
        'seconds': seconds,
        'latitude': lat,
        'longitude': lon,
        'timezone': tzDouble,
        'settings': {
          'observation_point': 'topocentric',
          'ayanamsha': 'lahiri',
        },
      };

      // Ensure no DateTime objects leak into payload
      payload.removeWhere((k, v) => v is DateTime);

      return payload;
    } catch (_) {
      return null;
    }
  } // In-memory cache for extended dashboard extras per profile

  static final Map<String, ExtendedDashboardData> _extendedCache = {};

  static bool _hasUsefulExtended(ExtendedDashboardData ed) {
    bool _notEmpty(String? s) => s != null && s.trim().isNotEmpty && s != '-';
    return _notEmpty(ed.moonSignName) ||
        _notEmpty(ed.nakshatra) ||
        _notEmpty(ed.rulingPlanet) ||
        _notEmpty(ed.moonHouse) ||
        _notEmpty(ed.sunSignName) ||
        _notEmpty(ed.ascendantName);
  }

  /// Get extended dashboard data (moon sign name/number, house, ruling planet, ascendant, etc.)
  /// Caches per profile id for the current session.
  static Future<ExtendedDashboardData?> getExtendedDashboard(
      String profileId) async {
    try {
      if (profileId.isEmpty) return null;

      // If cached but empty/useless, drop it so we can refetch fresh
      final cached = _extendedCache[profileId];
      if (cached != null && _hasUsefulExtended(cached)) {
        return cached;
      } else {
        _extendedCache.remove(profileId);
      }

      // First attempt: fetch current extras
      Future<ExtendedDashboardData?> _fetchOnce() async {
        final resp = await ApiService.getDashboardExtras(profileId);
        if (resp.success && resp.data != null) {
          final map = resp.data is Map<String, dynamic>
              ? resp.data as Map<String, dynamic>
              : {'data': resp.data};
          final ed = ExtendedDashboardData.fromJson(map);
          return ed;
        }
        return null;
      }

      ExtendedDashboardData? ed = await _fetchOnce();
      if (ed == null || !_hasUsefulExtended(ed)) {
        // Trigger backend generation and retry after a short delay
        await ApiService.generateDashboardExtras(profileId);
        await Future.delayed(const Duration(seconds: 2));
        ed = await _fetchOnce();
      }

      // Only cache when we have useful data
      if (ed != null && _hasUsefulExtended(ed)) {
        _extendedCache[profileId] = ed;
      }
      return ed;
    } catch (e) {
      return null;
    }
  }

  /// Clear cached extended dashboard data for a specific profile.
  static void clearExtendedDashboardCache(String profileId) {
    try {
      _extendedCache.remove(profileId);
    } catch (_) {}
  }
}

// ✅ NEW: Prediction model for AI-powered predictions
class Prediction {
  final String id;
  final String profileId;
  final String predictionType;
  final String predictionText;
  final String confidence;
  final String astrologyCalculationMethod;
  final Map<String, dynamic>? planetaryInfluences;
  final Map<String, dynamic>? houseInfluences;
  final DateTime? createdAt;
  final DateTime? validFrom;
  final DateTime? validTo;

  Prediction({
    required this.id,
    required this.profileId,
    required this.predictionType,
    required this.predictionText,
    required this.confidence,
    required this.astrologyCalculationMethod,
    this.planetaryInfluences,
    this.houseInfluences,
    this.createdAt,
    this.validFrom,
    this.validTo,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] ?? '',
      profileId: json['profile_id'] ?? '',
      predictionType: json['prediction_type'] ?? '',
      predictionText: json['prediction_text'] ?? '',
      confidence: json['confidence'] ?? '',
      astrologyCalculationMethod: json['astrology_calculation_method'] ?? '',
      planetaryInfluences: json['planetary_influences'],
      houseInfluences: json['house_influences'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      validFrom: json['valid_from'] != null
          ? DateTime.parse(json['valid_from'])
          : null,
      validTo:
          json['valid_to'] != null ? DateTime.parse(json['valid_to']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_id': profileId,
      'prediction_type': predictionType,
      'prediction_text': predictionText,
      'confidence': confidence,
      'astrology_calculation_method': astrologyCalculationMethod,
      'planetary_influences': planetaryInfluences,
      'house_influences': houseInfluences,
      'created_at': createdAt?.toIso8601String(),
      'valid_from': validFrom?.toIso8601String(),
      'valid_to': validTo?.toIso8601String(),
    };
  }
}
