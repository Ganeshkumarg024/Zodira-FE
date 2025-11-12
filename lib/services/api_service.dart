import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/constants.dart';
import '../config/env_config.dart';
import 'auth_service.dart';
import 'dart:developer' as developer;

// Standardized API Response class
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;

  ApiResponse({required this.success, this.data, this.error});

  factory ApiResponse.fromResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = response.body.isNotEmpty ? jsonDecode(response.body) : null;
      return ApiResponse(success: true, data: data);
    } else {
      String error = 'Unknown error';
      try {
        final errorData = jsonDecode(response.body);
        error = errorData['detail'] ?? errorData['message'] ?? 'API Error';
      } catch (e) {
        error = 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
      }
      return ApiResponse(success: false, error: error);
    }
  }
}

class ApiService {
  static String get _baseUrl => EnvConfig.apiBaseUrl;
  static const _storage = FlutterSecureStorage();

  // Unified header retrieval
  static Future<Map<String, String>> _getHeaders(
      {bool useAuth = true, String? accessToken}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (useAuth) {
      String? token = accessToken ?? await _storage.read(key: 'access_token');
      if (EnvConfig.enableDebugLogging) {
        developer.log('Auth token present: ${token != null}',
            name: 'AuthHeaders');
      }
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // Generic request handler with retry mechanism
  static Future<ApiResponse> _request(
      Future<http.Response> Function() requestFunction,
      {int maxRetries = 3}) async {
    int attempt = 0;

    while (attempt < maxRetries) {
      try {
        http.Response response = await requestFunction();

        if (EnvConfig.enableApiLogging) {
          developer.log('HTTP Response: ${response.statusCode}',
              name: 'ApiService');
          if (EnvConfig.enableDebugLogging) {
            developer.log('Response Body: ${response.body}',
                name: 'ApiService');
          }
        }

        // Handle different HTTP status codes
        if (response.statusCode >= 400 && response.statusCode < 500) {
          // Client errors - don't retry
          if (response.statusCode == 400) {
            return ApiResponse(
                success: false,
                error: 'Invalid request data. Please check your input.');
          } else if (response.statusCode == 401) {
            // Auto-refresh on 401 and retry once
            final refreshed = await AuthService.refreshAccessToken();
            if (refreshed != null && refreshed.isNotEmpty && attempt == 0) {
              attempt++;
              continue; // Retry once after token refresh
            }
            return ApiResponse(
                success: false,
                error: 'Authentication failed. Please login again.');
          } else if (response.statusCode == 403) {
            return ApiResponse(
                success: false,
                error:
                    'Access denied. You do not have permission for this operation.');
          } else if (response.statusCode == 404) {
            return ApiResponse(
                success: false, error: 'Requested resource not found.');
          } else if (response.statusCode == 429) {
            return ApiResponse(
                success: false,
                error: 'Too many requests. Please wait before trying again.');
          } else {
            String error = 'Client error occurred';
            try {
              final errorData = jsonDecode(response.body);
              error =
                  errorData['detail'] ?? errorData['message'] ?? 'Bad request';
            } catch (e) {
              error = 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
            }
            return ApiResponse(success: false, error: error);
          }
        } else if (response.statusCode >= 500) {
          // Server errors - retry with exponential backoff
          if (attempt < maxRetries - 1) {
            final delay =
                Duration(seconds: (1 << attempt)); // Exponential backoff
            developer.log('Server error, retrying in ${delay.inSeconds}s...',
                name: 'ApiService');
            await Future.delayed(delay);
            attempt++;
            continue;
          } else {
            return ApiResponse(
                success: false,
                error: 'Server error occurred. Please try again later.');
          }
        }

        // Optional debug for profile creation responses without leaking secrets
        if (EnvConfig.enableApiLogging &&
            response.request != null &&
            response.request!.method == 'POST' &&
            response.request!.url
                .toString()
                .contains(AppConstants.userProfilesEndpoint)) {
          developer.log('Profile creation response: ${response.statusCode}',
              name: 'ApiService');
        }

        return ApiResponse.fromResponse(response);
      } catch (e) {
        // Network errors - retry with exponential backoff
        if (attempt < maxRetries - 1) {
          final delay = Duration(seconds: (1 << attempt));
          developer.log('Network error, retrying in ${delay.inSeconds}s...',
              name: 'ApiService');
          await Future.delayed(delay);
          attempt++;
          continue;
        } else {
          developer.log('HTTP Error after $maxRetries attempts: $e',
              name: 'ApiService');
          return ApiResponse(success: false, error: 'Connection Error: $e');
        }
      }
    }

    // This should never be reached, but just in case
    return ApiResponse(
        success: false, error: 'Maximum retry attempts exceeded');
  }

  // Specific Endpoint Implementations
  static Future<ApiResponse> initiateAuth(String identifier) async {
    return await postEndpoint(
        AppConstants.authInitiateEndpoint, {'identifier': identifier},
        useAuth: false);
  }

  static Future<ApiResponse> verifyOtp(String sessionId, String otp) async {
    return await postEndpoint(
      AppConstants.authVerifyOtpEndpoint,
      {'session_id': sessionId, 'otp_code': otp},
      useAuth: false,
    );
  }

  // Google OAuth: POST id_token to backend
  static Future<ApiResponse> postGoogleOAuth(String idToken) async {
    // POST /api/v1/auth/google-oauth
    return await postEndpoint(
      '/auth/google-oauth',
      {'id_token': idToken},
      useAuth: false,
    );
  }

  static Future<ApiResponse> createProfile(Map<String, dynamic> data,
      {String? accessToken}) async {
    return await postEndpoint(AppConstants.userProfilesEndpoint, data,
        accessToken: accessToken);
  }

  static Future<ApiResponse> getUserStatus(String userId,
      {String? accessToken}) async {
    return await getEndpoint('${AppConstants.userInfoEndpoint}$userId',
        accessToken: accessToken);
  }

  static Future<ApiResponse> createUser(String userId,
      {String? accessToken}) async {
    return await postEndpoint('${AppConstants.userEndpoint}$userId', {},
        accessToken: accessToken);
  }

  static Future<ApiResponse> getUserProfiles({String? accessToken}) async {
    return await getEndpoint(AppConstants.userProfilesEndpoint,
        accessToken: accessToken);
  }

  static Future<ApiResponse> getUserInfo(String userId,
      {String? accessToken}) async {
    return await getEndpoint('${AppConstants.userInfoEndpoint}$userId',
        accessToken: accessToken);
  }

  static Future<ApiResponse> getGoogleLoginUrl() async {
    return await getEndpoint(AppConstants.authGoogleLoginEndpoint,
        useAuth: false);
  }

  // ✅ UPDATED: Enhanced Authentication Endpoints (Session Management)
  static Future<ApiResponse> checkPersistentLogin() async {
    return await postEndpoint(AppConstants.persistentLoginEndpoint, {},
        useAuth: false);
  }

  static Future<ApiResponse> logout() async {
    return await postEndpoint(AppConstants.logoutEndpoint, {});
  }

  static Future<ApiResponse> getUserSessions() async {
    return await getEndpoint(AppConstants.userSessionsEndpoint);
  }

  // ✅ NEW: Comprehensive User Details Endpoint
  static Future<ApiResponse> getUserDetails() async {
    return await getEndpoint(AppConstants.userDetailsEndpoint);
  }

  // Enhanced Profile Endpoints (SPEC)
  static Future<ApiResponse> generateProfileChart(String profileId) async {
    // POST /api/v1/enhanced/profiles/{profile_id}/generate-chart
    return await postEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.generateChartEndpoint}',
        {});
  }

  static Future<ApiResponse> getProfileComplete(String profileId) async {
    // GET /api/v1/enhanced/profiles/{profile_id}/complete
    return await getEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.completeProfileEndpoint}');
  }

  static Future<ApiResponse> getProfilePredictions(String profileId) async {
    // GET /api/v1/enhanced/profiles/{profile_id}/predictions
    return await getEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profilePredictionsEndpoint}');
  }

  static Future<ApiResponse> generatePrediction(
      String profileId, String predictionType) async {
    // POST /api/v1/enhanced/profiles/{profile_id}/predictions/{prediction_type}
    return await postEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profilePredictionsEndpoint}/$predictionType',
        {});
  }

  static Future<ApiResponse> refreshProfilePredictions(String profileId) async {
    // POST /api/v1/enhanced/profiles/{profile_id}/refresh-predictions
    return await postEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.refreshPredictionsEndpoint}',
        {});
  }

  // Marriage Matching Endpoints (SPEC)
  static Future<ApiResponse> generateMarriageMatch(
      Map<String, dynamic> matchData) async {
    // POST /api/v1/enhanced/marriage-matching/generate

    // Handle backward compatibility for 'pride' key (typo in requirement)
    if (matchData.containsKey('pride') && !matchData.containsKey('bride')) {
      developer.log(
          'Warning: Using deprecated "pride" key, consider using "bride"',
          name: 'ApiService');
      matchData = Map.from(matchData);
      matchData['bride'] = matchData.remove('pride');
    }

    // Security: Sanitize sensitive data before sending to API
    final sanitizedData = _sanitizeSensitiveData(matchData);

    return await postEndpoint(
        AppConstants.marriageMatchingGenerateEndpoint, sanitizedData);
  }

  // Sanitize sensitive data for logging and security
  static Map<String, dynamic> _sanitizeSensitiveData(
      Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);

    // Remove or mask sensitive fields in nested objects
    if (sanitized.containsKey('groom')) {
      final groom = Map<String, dynamic>.from(sanitized['groom']);
      if (groom.containsKey('firstName')) {
        groom['firstName'] = '***';
      }
      if (groom.containsKey('lastName')) {
        groom['lastName'] = '***';
      }
      if (groom.containsKey('birthDateTime')) {
        groom['birthDateTime'] = '***';
      }
      sanitized['groom'] = groom;
    }

    if (sanitized.containsKey('bride')) {
      final bride = Map<String, dynamic>.from(sanitized['bride']);
      if (bride.containsKey('firstName')) {
        bride['firstName'] = '***';
      }
      if (bride.containsKey('lastName')) {
        bride['lastName'] = '***';
      }
      if (bride.containsKey('birthDateTime')) {
        bride['birthDateTime'] = '***';
      }
      sanitized['bride'] = bride;
    }

    return sanitized;
  }

  static Future<ApiResponse> getMarriageMatch(String matchId) async {
    // GET /api/v1/enhanced/marriage-matching/{match_id}
    return await getEndpoint(
        '${AppConstants.marriageMatchingDetailsEndpoint}$matchId');
  }

  static Future<ApiResponse> getProfileMarriageMatches(String profileId) async {
    // GET /api/v1/enhanced/profiles/{profile_id}/marriage-matches
    return await getEndpoint(
        '${AppConstants.enhancedProfilesBase}$profileId${AppConstants.profileMarriageMatchesEndpoint}');
  }

  // Dashboard Endpoint
  static Future<ApiResponse> getDashboard() async {
    return await getEndpoint(AppConstants.dashboardEndpoint);
  }

  // --- Generic HTTP Method Implementations ---

  static Future<ApiResponse> getEndpoint(String endpoint,
      {bool useAuth = true, String? accessToken}) async {
    return _request(() async {
      final headers =
          await _getHeaders(useAuth: useAuth, accessToken: accessToken);
      developer.log('GET $_baseUrl$endpoint', name: 'ApiService');
      return http.get(Uri.parse('$_baseUrl$endpoint'), headers: headers);
    });
  }

  static Future<ApiResponse> postEndpoint(
      String endpoint, Map<String, dynamic> data,
      {bool useAuth = true, String? accessToken}) async {
    return _request(() async {
      final headers =
          await _getHeaders(useAuth: useAuth, accessToken: accessToken);

      // Optional request logging without secrets
      if (EnvConfig.enableApiLogging) {
        final safeHeaders = Map.of(headers)..remove('Authorization');
        developer.log('POST $_baseUrl$endpoint', name: 'ApiService');
        if (EnvConfig.enableDebugLogging) {
          developer.log('Headers: $safeHeaders', name: 'ApiService');
          developer.log('Body: ${jsonEncode(data)}', name: 'ApiService');
        }
      }

      return http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
    });
  }

  static Future<ApiResponse> putEndpoint(
      String endpoint, Map<String, dynamic> data,
      {bool useAuth = true, String? accessToken}) async {
    return _request(() async {
      final headers =
          await _getHeaders(useAuth: useAuth, accessToken: accessToken);
      return http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
    });
  }

  static Future<ApiResponse> deleteEndpoint(String endpoint,
      {bool useAuth = true, String? accessToken}) async {
    return _request(() async {
      final headers =
          await _getHeaders(useAuth: useAuth, accessToken: accessToken);
      return http.delete(Uri.parse('$_baseUrl$endpoint'), headers: headers);
    });
  }

  // Astrology per-part chart endpoints (tabbed charts)
  static Future<ApiResponse> getAstrologyChartPart(
      String profileId, String chartType) async {
    // GET /astrology/profiles/{profile_id}/charts/{chart_type}
    // chartType: rasi | navamsa | d10 | chandra | shadbala
    // Note: EnvConfig.apiBaseUrl already includes /api/v1
    return await getEndpoint(
        '/astrology/profiles/$profileId/charts/$chartType');
  }

  // Optional combined endpoint for overview/fallback
  static Future<ApiResponse> getAstrologyChartsCombined(
      String profileId) async {
    // GET /astrology/profiles/{profile_id}/charts/combined
    // Note: EnvConfig.apiBaseUrl already includes /api/v1
    return await getEndpoint('/astrology/profiles/$profileId/charts/combined');
  }

  // Dashboard extras endpoints
  static Future<ApiResponse> generateDashboardExtras(String profileId) async {
    // POST /astrology/profiles/{profile_id}/dashboard-extras/generate
    return await postEndpoint(
      '/astrology/profiles/$profileId/dashboard-extras/generate',
      {},
    );
  }

  static Future<ApiResponse> getDashboardExtras(String profileId) async {
    // GET /astrology/profiles/{profile_id}/dashboard-extras
    return await getEndpoint(
      '/astrology/profiles/$profileId/dashboard-extras',
    );
  }

  // Astrology generation endpoints (payload-shaped)
  static Future<ApiResponse> generateAstrologyChartsAll(
      String profileId, Map<String, dynamic> payload) async {
    // POST /astrology/profiles/{profile_id}/charts/generate-all
    // Note: EnvConfig.apiBaseUrl already includes /api/v1
    return await postEndpoint(
        '/astrology/profiles/$profileId/charts/generate-all', payload);
  }

  static Future<ApiResponse> generateAstrologyChartPart(
      String profileId, String chartType, Map<String, dynamic> payload) async {
    // POST /astrology/profiles/{profile_id}/charts/{chart_type}/generate
    // chartType: rasi | navamsa | d10 | chandra | shadbala
    return await postEndpoint(
        '/astrology/profiles/$profileId/charts/$chartType/generate', payload);
  }
}
