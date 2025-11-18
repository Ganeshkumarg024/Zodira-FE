// ✅ NEW: Comprehensive Authentication Service for Production Backend
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'api_service.dart';
import '../config/constants.dart';
import '../config/env_config.dart';

class AuthResponse {
  final String sessionId;
  final String message;
  final bool requiresOtp;

  AuthResponse({
    required this.sessionId,
    required this.message,
    required this.requiresOtp,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      sessionId: json['session_id'] ?? '',
      message: json['message'] ?? '',
      requiresOtp: json['requires_otp'] ?? false,
    );
  }
}

class AuthVerifyResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String message;
  final UserInfo userInfo;
  final String? persistentSessionToken;

  AuthVerifyResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.message,
    required this.userInfo,
    this.persistentSessionToken,
  });

  factory AuthVerifyResponse.fromJson(Map<String, dynamic> json) {
    return AuthVerifyResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      userId: json['user_id'] ?? '',
      message: json['message'] ?? '',
      userInfo: UserInfo.fromJson(json['user_info'] ?? {}),
      persistentSessionToken: json['persistent_session_token'],
    );
  }
}

class UserInfo {
  final String id;
  final String identifier;
  final String? displayName;
  final String? subscriptionType;
  final DateTime? createdAt;

  UserInfo({
    required this.id,
    required this.identifier,
    this.displayName,
    this.subscriptionType,
    this.createdAt,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? '',
      identifier: json['identifier'] ?? '',
      displayName: json['display_name'],
      subscriptionType: json['subscription_type'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // ✅ UPDATED: Use new authentication initiation
  static Future<AuthResponse> initiateAuth(String identifier) async {
    final response = await ApiService.postEndpoint(
      AppConstants.authInitiateEndpoint,
      {'identifier': identifier},
      useAuth: false,
    );

    if (response.success && response.data != null) {
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Authentication initiation failed');
  }

  // ✅ UPDATED: Use new OTP verification
  static Future<AuthVerifyResponse> verifyOTP(
      String sessionId, String otpCode) async {
    final response = await ApiService.postEndpoint(
      AppConstants.authVerifyOtpEndpoint,
      {'session_id': sessionId, 'otp_code': otpCode},
      useAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final authResponse = AuthVerifyResponse.fromJson(data);

      // Store tokens securely
      await _storage.write(
          key: 'access_token', value: authResponse.accessToken);
      await _storage.write(
          key: 'refresh_token', value: authResponse.refreshToken);
      await _storage.write(key: 'user_id', value: authResponse.userId);
      if (authResponse.persistentSessionToken != null) {
        await _storage.write(
            key: 'persistent_session_token', value: authResponse.persistentSessionToken!);
      }

      return authResponse;
    }
    throw Exception(response.error ?? 'OTP verification failed');
  }

  // ✅ UPDATED: Google OAuth with new endpoints
  static Future<String> getGoogleLoginUrl() async {
    final response = await ApiService.getEndpoint(
      AppConstants.authGoogleLoginEndpoint,
      useAuth: false,
    );

    if (response.success && response.data != null) {
      return response.data['url'] as String;
    }
    throw Exception(response.error ?? 'Google OAuth URL generation failed');
  }

  // ✅ NEW: Comprehensive user details endpoint
  static Future<UserInfo> getUserDetails() async {
    final response =
        await ApiService.getEndpoint(AppConstants.userDetailsEndpoint);

    if (response.success && response.data != null) {
      return UserInfo.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception(response.error ?? 'Failed to get user details');
  }

  // ✅ NEW: Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: 'access_token');
    return token != null && token.isNotEmpty;
  }

  // ✅ NEW: Logout and clear stored tokens
  static Future<void> logout() async {
    try {
      await ApiService.postEndpoint(AppConstants.logoutEndpoint, {});
    } catch (e) {
      // Continue with local logout even if server logout fails
      developer.log('Server logout failed, continuing with local logout: $e',
          name: 'AuthService');
    } finally {
      // Clear all stored authentication data
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'user_id');
      await _storage.delete(key: 'persistent_session_token');
    }
  }

  // ✅ NEW: Get stored user ID
  static Future<String?> getCurrentUserId() async {
    return await _storage.read(key: 'user_id');
  }

  // ✅ NEW: Refresh access token using persistent session
  static Future<String?> refreshAccessToken() async {
    final persistentSessionToken = await _storage.read(key: 'persistent_session_token');
    if (persistentSessionToken == null) return null;

    try {
      final response = await http.post(
        Uri.parse('${EnvConfig.apiBaseUrl}/enhanced/auth/persistent-login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $persistentSessionToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access_token'] as String?;
        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _storage.write(key: 'access_token', value: newAccessToken);
          return newAccessToken;
        }
      } else {
        developer.log(
            'Persistent login failed: ${response.statusCode} ${response.body}',
            name: 'AuthService');
      }
    } catch (e) {
      developer.log('Token refresh failed: $e', name: 'AuthService');
    }
    return null;
  }

  // ✅ NEW: Google Sign-In (client) -> Backend OAuth Exchange
  // Flow:
  // 1) Use google_sign_in with serverClientId = EnvConfig.googleClientId
  // 2) Obtain idToken from GoogleSignInAuthentication
  // 3) POST { "id_token": "<idToken>" } to /api/v1/auth/google-oauth
  // 4) Securely store access_token and user_id, return full backend payload
  static Future<Map<String, dynamic>> googleSignInAndAuthenticate() async {
    // Validate GOOGLE_CLIENT_ID presence for Web and server-side verification
    final clientId = EnvConfig.googleClientId;
    if (clientId.isEmpty || clientId == 'your_google_client_id') {
      throw Exception(
        'GOOGLE_CLIENT_ID is not configured. '
        'Pass --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID at build/run time '
        'to match backend settings.google_client_id, or add a <meta name="google-signin-client_id" content="CLIENT_ID" /> in web/index.html.',
      );
    }

    // For Web, google_sign_in requires clientId; for mobile, serverClientId is used for server auth code/idToken.
    final googleSignIn = GoogleSignIn(
      clientId: clientId, // required on Web (fixes: ClientID not set)
      serverClientId:
          clientId, // used on Android/iOS for server-side verification
      scopes: const ['email', 'profile'],
    );

    final account = await googleSignIn.signIn();
    if (account == null) {
      throw Exception('Google sign-in cancelled by user');
    }

    final googleAuth = await account.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null || idToken.isEmpty) {
      // Typically indicates SHA-1 / OAuth client misconfiguration or missing clientId on Web
      throw Exception(
        'Google sign-in did not return an ID token. '
        'Ensure the Android/iOS OAuth client is configured with correct package/bundle and SHA-1, '
        'and that clientId/serverClientId equals your Web Client ID.',
      );
    }

    final res = await ApiService.postGoogleOAuth(idToken);
    if (!res.success || res.data == null) {
      throw Exception(res.error ?? 'Google OAuth exchange failed');
    }

    final Map<String, dynamic> data = res.data as Map<String, dynamic>;

    // Persist tokens securely (never log in production)
    final accessToken = data['access_token']?.toString();
    final userId = data['user_id']?.toString();
    final persistentSessionToken = data['persistent_session_token']?.toString();

    if (accessToken != null && accessToken.isNotEmpty) {
      await _storage.write(key: 'access_token', value: accessToken);
    }
    if (userId != null && userId.isNotEmpty) {
      await _storage.write(key: 'user_id', value: userId);
    }
    if (persistentSessionToken != null && persistentSessionToken.isNotEmpty) {
      await _storage.write(key: 'persistent_session_token', value: persistentSessionToken);
    }

    return data;
  }
}
