import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../config/constants.dart';
import '../models/user_profile.dart';
import '../models/session.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/local_config.dart';
import '../services/cache_service.dart';

enum AuthState {
  unauthenticated,
  authenticating,
  otpSent,
  authenticated,
  error,
}

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  AuthState _authState = AuthState.unauthenticated;
  String? _errorMessage;
  Session? _session;
  UserProfile? _userProfile;
  bool _isNewUser = false;
  bool _isCreatingProfile = false;
  String? _nextStep;
  String? _authType; // Track authentication method (email, google, etc.)

  // Getters
  AuthState get authState => _authState;
  String? get errorMessage => _errorMessage;
  UserProfile? get userProfile => _userProfile;
  String? get userId => _session?.userId;
  String? get accessToken => _session?.accessToken;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isAuthenticating => _authState == AuthState.authenticating;
  bool get isOtpSent => _authState == AuthState.otpSent;
  bool get isNewUser => _isNewUser;
  bool get isCreatingProfile => _isCreatingProfile;
  String? get authType => _authType;
  String get nextStep {
    if (isAuthenticated &&
        !isCreatingProfile &&
        (_userProfile == null || !_userProfile!.profileComplete)) {
      // For Google-authenticated users, go to dashboard instead of forcing profile creation
      if (_authType == 'google') {
        return 'dashboard';
      }
      return 'create_profile';
    }
    return _nextStep ?? 'dashboard';
  }

  // Check Auth Status - Synchronous persistent login validation
  Future<void> checkAuthStatus() async {
    try {
      // Check if user is authenticated using new auth service
      final isAuthenticated = await AuthService.isAuthenticated();

      if (isAuthenticated) {
        try {
          // Try to load cached user profile first
          await _loadCachedUserProfile();

          // If no cached profile or it's expired, fetch from backend
          if (_userProfile == null) {
            await _fetchAndCacheUserProfile();
          } else {
            print('AuthProvider - Using cached user profile');
          }

          // Get current user ID
          final userId = await AuthService.getCurrentUserId();
          if (userId != null) {
            _session = Session(
              userId: userId,
              accessToken: await _storage.read(key: 'access_token') ?? '',
              sessionId:
                  await _storage.read(key: 'persistent_session_token') ?? '',
            );
          }

          _authState = AuthState.authenticated;
          _nextStep = 'dashboard';
          print('AuthProvider - User authenticated with cached/backend data');
        } catch (e) {
          print('AuthProvider - Error getting user details: $e');
          // Continue with authenticated state but no user details
          _authState = AuthState.authenticated;
          _nextStep = 'dashboard';
        }
      } else {
        // No stored credentials - user needs to login normally
        _authState = AuthState.unauthenticated;
        print('AuthProvider - No stored credentials, user needs to login');
      }
    } catch (e) {
      print('AuthProvider - Error checking auth status: $e');
      _authState = AuthState.unauthenticated;
    }
    // Ensure we always notify listeners
    notifyListeners();
  }

  // Load cached user profile
  Future<void> _loadCachedUserProfile() async {
    try {
      final cachedProfile = await _storage.read(key: 'cached_user_profile');
      if (cachedProfile != null) {
        final profileData = json.decode(cachedProfile);
        final timestamp = DateTime.parse(profileData['timestamp']);

        // Check if cache is still valid (24 hours)
        if (DateTime.now().difference(timestamp).inHours < 24) {
          _userProfile = UserProfile.fromJson(profileData['profile']);
          // Mirror a lightweight overview into CacheService for fast ProfileView rendering
          try {
            await CacheService.set('user_profile_overview', {
              'display_name': _userProfile!.displayName,
              'email': _userProfile!.email,
              'subscription_type': _userProfile!.subscriptionType,
            });
          } catch (_) {}
          print('AuthProvider - Loaded cached user profile');
        } else {
          // Cache expired, remove it
          await _storage.delete(key: 'cached_user_profile');
          print('AuthProvider - Cached profile expired, removed');
        }
      }
    } catch (e) {
      print('AuthProvider - Error loading cached profile: $e');
    }
  }

  // Fetch user profile from backend and cache it
  Future<void> _fetchAndCacheUserProfile() async {
    try {
      final userInfo = await AuthService.getUserDetails();

      // Create user profile from user info
      _userProfile = UserProfile(
        id: userInfo.id,
        displayName: userInfo.displayName ?? 'User',
        email: userInfo.identifier,
        subscriptionType: userInfo.subscriptionType ?? 'free',
        language: 'en',
        timezone: 'Asia/Kolkata',
        profileComplete: true,
      );

      // Cache the user profile
      await _cacheUserProfile();
      print('AuthProvider - Fetched and cached user profile');
    } catch (e) {
      print('AuthProvider - Error fetching user profile: $e');
      throw e;
    }
  }

  // Cache user profile data
  Future<void> _cacheUserProfile() async {
    try {
      if (_userProfile != null) {
        final cacheData = {
          'profile': _userProfile!.toJson(),
          'timestamp': DateTime.now().toIso8601String(),
        };
        await _storage.write(
            key: 'cached_user_profile', value: json.encode(cacheData));
        // Also persist a lightweight overview in CacheService
        try {
          await CacheService.set('user_profile_overview', {
            'display_name': _userProfile!.displayName,
            'email': _userProfile!.email,
            'subscription_type': _userProfile!.subscriptionType,
          });
        } catch (_) {}
        print('AuthProvider - User profile cached successfully');
      }
    } catch (e) {
      print('AuthProvider - Error caching user profile: $e');
    }
  }

  Future<void> _validateRegularSession(
      String accessToken, String userId) async {
    try {
      final response =
          await ApiService.getUserInfo(userId, accessToken: accessToken);

      if (response.success) {
        _userProfile = UserProfile.fromJson(response.data);
        _authState = AuthState.authenticated;
        _nextStep = 'dashboard'; // Always go to analyzing screen first
        await _storage.write(key: 'access_token', value: accessToken);
        await _storage.write(key: 'user_id', value: userId);
        print('AuthProvider - Regular session validated, user authenticated');
      } else {
        throw Exception(response.error);
      }
    } catch (e) {
      // Token invalid or API unreachable, clear stored data
      print('AuthProvider - Regular session invalid, clearing stored data: $e');
      await _clearStoredSession();
      _authState = AuthState.unauthenticated;
    }
  }

  // Helper method to clear stored session data
  Future<void> _clearStoredSession() async {
    await _storage.delete(key: 'persistent_session_token');
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'user_id');
    _session = null;
    print('AuthProvider - All session data cleared');
  }

  // Initiate Authentication
  Future<bool> initiateAuth(String identifier) async {
    try {
      _authState = AuthState.authenticating;
      _errorMessage = null;
      notifyListeners();

      final response = await ApiService.initiateAuth(identifier);

      if (response.success) {
        _session = Session(
          sessionId: response.data['session_id'],
          accessToken: '',
          userId: '',
        );
        _isNewUser = response.data['is_new_user'] ?? false;
        if (response.data['debug_otp'] != null) {
          print('Debug OTP: ${response.data['debug_otp']}');
        }
      } else {
        throw Exception(response.error);
      }

      // Set state to indicate OTP was sent successfully
      _authState = AuthState.otpSent;
      notifyListeners();

      return true;
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String otp,
      {Map<String, dynamic>? profileData}) async {
    if (_session == null || _session!.sessionId == null) {
      _errorMessage = 'Session not found. Please try again.';
      _authState = AuthState.error;
      notifyListeners();
      return false;
    }

    try {
      _authState = AuthState.authenticating;
      _errorMessage = null;
      notifyListeners();

      final Map<String, dynamic> requestBody = {
        'session_id': _session!.sessionId,
        'otp_code': otp,
      };

      // Include profile data for new users
      if (profileData != null && profileData.isNotEmpty) {
        requestBody['profile_data'] = profileData;
      }

      final response = await ApiService.verifyOtp(
        _session!.sessionId!,
        otp,
      );

      if (!response.success) {
        throw Exception(response.error);
      }

      print('AuthProvider - Full backend response: ${response.data}');

      _session = Session.fromJson(response.data);
      print('AuthProvider - Session parsed: $_session');

      // Extract auth type from JWT token for OTP authentication
      final tokenFromResponse = response.data['access_token'];
      if (tokenFromResponse != null) {
        final jwtPayload = _decodeJwtPayload(tokenFromResponse);
        _authType = jwtPayload?['auth_type'] ?? 'email';
        print('AuthProvider - Auth type from JWT: $_authType');
      }

      // Store next_step for navigation
      _nextStep = response.data['next_step'];
      print('AuthProvider - Next step: $_nextStep');

      // Set new user flag from response
      _isNewUser = response.data['is_new_user'] ?? false;
      print('AuthProvider - Is new user: $_isNewUser');

      // Check if required session fields are present
      if (_session!.accessToken == null || _session!.userId == null) {
        _errorMessage =
            'Authentication failed. Please check your OTP and try again.';
        _authState = AuthState.error;
        notifyListeners();
        return false;
      }

      // For new users, profile was created during verify-otp, so user_data should be in response
      if (_isNewUser && response.data['user_data'] != null) {
        _userProfile = UserProfile.fromJson(response.data['user_data']);
        await _cacheUserProfile();
        print(
            'AuthProvider - New user profile created and cached: $_userProfile');
      } else if (!_isNewUser) {
        // For existing users, try to fetch user info
        print(
            'AuthProvider - Fetching user info for user: ${_session!.userId}');
        try {
          final userInfoResponse = await ApiService.getUserInfo(
              _session!.userId!,
              accessToken: _session!.accessToken);
          if (userInfoResponse.success) {
            _userProfile = UserProfile.fromJson(userInfoResponse.data);
            await _cacheUserProfile();
          }
          print('AuthProvider - UserProfile loaded and cached: $_userProfile');
        } catch (e) {
          print('AuthProvider - User info fetch failed: $e');
          // Don't fail authentication if user info fetch fails
          _userProfile = null;
        }
      }

      final accessToken = response.data['access_token'];
      final userId = response.data['user_id'];

      if (accessToken != null && userId != null) {
        await _storage.write(key: 'access_token', value: accessToken);
        await _storage.write(key: 'user_id', value: userId);

        // Store persistent session token if provided by backend
        if (response.data['persistent_session_token'] != null) {
          await _storage.write(
              key: 'persistent_session_token',
              value: response.data['persistent_session_token']);
          print('AuthProvider - Persistent session token stored');
        }

        _session = Session(
          accessToken: accessToken,
          userId: userId,
          sessionId: response.data['persistent_session_token'] ?? '',
        );
        _authState = AuthState.authenticated;
      } else {
        throw Exception('Access token or user ID is null');
      }
      print('AuthProvider - Auth state set to authenticated');
      notifyListeners();
      return true;
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Check profile status
  Future<void> checkProfileStatus() async {
    final userId = _session?.userId;
    if (userId != null && _session?.accessToken != null) {
      try {
        final response = await ApiService.getUserStatus(userId,
            accessToken: _session?.accessToken);
        if (response.success && response.data['next_step'] != null) {
          _nextStep = response.data['next_step'];
          notifyListeners();
        }
      } catch (e) {
        print('AuthProvider - Error checking profile status: $e');
      }
    }
  }

  // Refresh user profile
  Future<void> refreshUserProfile() async {
    if (_session?.userId != null && _session?.accessToken != null) {
      try {
        final response = await ApiService.getUserInfo(_session!.userId!,
            accessToken: _session!.accessToken!);
        if (response.success) {
          _userProfile = UserProfile.fromJson(response.data);
          await _cacheUserProfile();
          notifyListeners();
        }
      } catch (e) {
        print('AuthProvider - Error refreshing user profile: $e');
      }
    }
  }

  Future<void> profileCreated() async {
    final prefs = await SharedPreferences.getInstance();
  }

  // Create profile
  Future<bool> createProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await ApiService.createProfile(profileData);
      print('AuthProvider - Create profile response: $response');
      if (response.success) {
        _nextStep = 'dashboard';
        _isCreatingProfile = false;
        notifyListeners();
        return true;
      } else {
        throw Exception(response.error);
      }
    } catch (e) {
      print('AuthProvider - Error creating profile: $e');
      return false;
    }
  }

  // Helper method to decode JWT payload
  Map<String, dynamic>? _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return json.decode(decoded);
    } catch (e) {
      print('AuthProvider - Error decoding JWT: $e');
      return null;
    }
  }

  // Get Google Login URL
  Future<void> handleGoogleRedirect(Uri redirectedUri) async {
    final accessToken = redirectedUri.queryParameters['access_token'];
    final userId = redirectedUri.queryParameters['user_id'];
    final nextStep = redirectedUri.queryParameters['next_step'];

    if (accessToken != null && userId != null) {
      // Extract auth type from JWT token
      final jwtPayload = _decodeJwtPayload(accessToken);
      _authType = jwtPayload?['auth_type'] ?? 'unknown';
      print('AuthProvider - Auth type from JWT: $_authType');

      await _storage.write(key: 'access_token', value: accessToken);
      await _storage.write(key: 'user_id', value: userId);

      _session = Session(
        accessToken: accessToken,
        userId: userId,
        sessionId: '',
      );

      _nextStep = nextStep;
      _authState = AuthState.authenticated;

      try {
        final response =
            await ApiService.getUserInfo(userId, accessToken: accessToken);
        if (response.success) {
          _userProfile = UserProfile.fromJson(response.data);
          await _cacheUserProfile();
        }
      } catch (e) {
        // Handle error if user info fetch fails
      }

      notifyListeners();
    }
  }

  // Enhanced Sign out with backend logout
  Future<void> signOut() async {
    try {
      // Call backend logout if we have a persistent session
      if (_session?.sessionId?.isNotEmpty == true) {
        await ApiService.logout();
      }
    } catch (e) {
      print('AuthProvider - Backend logout failed: $e');
      // Continue with local logout even if backend fails
    } finally {
      // Clear all stored data
      await _clearStoredSession();
      _authState = AuthState.unauthenticated;
      _userProfile = null;
      _errorMessage = null;
      _session = null;
      _authType = null;
      _nextStep = null;
      notifyListeners();
    }
  }

  // Set user profile (for profile creation scenarios)
  void setUserProfile(UserProfile profile) {
    _userProfile = profile;
    notifyListeners();
  }

  // Finish profile creation process (success or failure)
  void finishProfileCreation() {
    _isCreatingProfile = false;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset authentication state (useful for retry scenarios)
  void resetAuthState() {
    if (_authState != AuthState.authenticated) {
      _authState = AuthState.unauthenticated;
      _errorMessage = null;
      _session = null;
      _isNewUser = false;
      _isCreatingProfile = false;
      _nextStep = null;
      _authType = null;
      notifyListeners();
    }
  }

  // Retry authentication with same identifier
  Future<bool> retryInitiateAuth(String identifier) async {
    resetAuthState();
    return initiateAuth(identifier);
  }

  // Google Sign-In (client) -> Backend OAuth exchange -> Persist session
  Future<bool> signInWithGoogle() async {
    try {
      _authState = AuthState.authenticating;
      _errorMessage = null;
      notifyListeners();

      final data = await AuthService.googleSignInAndAuthenticate();

      _authType = 'google';
      _nextStep = (data['next_step']?.toString() ?? 'dashboard');
      _isNewUser = data['is_new_user'] == true;

      final accessToken = data['access_token']?.toString() ?? '';
      final userId = data['user_id']?.toString() ?? '';

      // Optionally cache user_data for instant UI
      final userData = data['user_data'];
      if (userData != null) {
        try {
          _userProfile = UserProfile.fromJson(userData as Map<String, dynamic>);
          await _cacheUserProfile();
        } catch (_) {}
      }

      if (accessToken.isEmpty || userId.isEmpty) {
        throw Exception('Invalid OAuth response from server');
      }

      _session = Session(
        accessToken: accessToken,
        userId: userId,
        sessionId: '',
      );

      _authState = AuthState.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
