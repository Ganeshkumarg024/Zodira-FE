import 'dart:developer' as developer;

// ✅ NEW: Production Environment Configuration
class EnvConfig {
  static const bool enableAiAnalysis = true;

  // ✅ UPDATED: API Configuration
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://zodirabackend-506518268983.asia-east1.run.app/api/v1',
        // 'http://localhost:8002/api/v1',
  );

  // FreeAstrologyAPI configuration
  static const String freeAstrologyApiBaseUrl = String.fromEnvironment(
    'FREE_ASTROLOGY_API_BASE_URL',
    defaultValue: '',
  );

  static const String freeAstrologyApiKey = String.fromEnvironment(
    'FREE_ASTROLOGY_API_KEY',
    defaultValue: '',
  );

  static bool get enableFreeAstrologyApi => freeAstrologyApiKey.isNotEmpty;
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  // ✅ NEW: Feature Flags
  static bool get enableRealAstrology =>
      const String.fromEnvironment('ENABLE_REAL_ASTROLOGY',
              defaultValue: 'true')
          .toLowerCase() ==
      'true';

  static bool get enableAiPredictions =>
      const String.fromEnvironment('ENABLE_AI_PREDICTIONS',
              defaultValue: 'true')
          .toLowerCase() ==
      'true';

  static bool get enableMarriageCompatibility =>
      const String.fromEnvironment('ENABLE_MARRIAGE_COMPATIBILITY',
              defaultValue: 'true')
          .toLowerCase() ==
      'true';

  static bool get enableCaching =>
      const String.fromEnvironment('ENABLE_CACHING', defaultValue: 'true')
          .toLowerCase() ==
      'true';

  // ✅ NEW: Environment Detection
  static String get environment =>
      const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development');

  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
  static bool get isTesting => environment == 'testing';

  // ✅ NEW: API Timeouts
  static Duration get apiTimeout => Duration(
        seconds: int.fromEnvironment('API_TIMEOUT_SECONDS', defaultValue: 30),
      );

  static Duration get cacheTimeout => Duration(
        minutes: int.fromEnvironment('CACHE_TIMEOUT_MINUTES', defaultValue: 60),
      );

  // ✅ NEW: Logging Configuration
  static bool get enableDebugLogging =>
      const String.fromEnvironment('ENABLE_DEBUG_LOGGING', defaultValue: 'true')
          .toLowerCase() ==
      'true';

  static bool get enableApiLogging =>
      const String.fromEnvironment('ENABLE_API_LOGGING', defaultValue: 'true')
          .toLowerCase() ==
      'true';

  // ✅ NEW: Analytics Configuration
  static String get analyticsKey =>
      const String.fromEnvironment('ANALYTICS_KEY', defaultValue: '');

  static bool get enableAnalytics =>
      const String.fromEnvironment('ENABLE_ANALYTICS', defaultValue: 'false')
          .toLowerCase() ==
      'true';

  // ✅ NEW: OpenAI / ChatGPT Configuration
  static String get openAiApiKey =>
      const String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

  static bool get enableChatGPT =>
      const String.fromEnvironment('ENABLE_CHATGPT', defaultValue: 'true')
          .toLowerCase() ==
      'true';

  // ✅ NEW: Payment Configuration
  static String get razorpayKey => const String.fromEnvironment('RAZORPAY_KEY',
      defaultValue: 'your_razorpay_key');

  static bool get enablePayments =>
      const String.fromEnvironment('ENABLE_PAYMENTS', defaultValue: 'true')
          .toLowerCase() ==
      'true';

  // ✅ NEW: App Configuration
  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  static const int appBuildNumber = int.fromEnvironment(
    'APP_BUILD_NUMBER',
    defaultValue: 1,
  );

  // ✅ NEW: Feature-specific configurations
  static const Map<String, dynamic> astrologyConfig = {
    'enable_western_astrology': true,
    'enable_vedic_astrology': true,
    'enable_nakshatra_calculations': true,
    'enable_dosha_analysis': true,
    'enable_planetary_positions': true,
    'enable_house_calculations': true,
  };

  static const Map<String, dynamic> aiConfig = {
    'enable_chatgpt_predictions': true,
    'enable_marriage_compatibility': true,
    'enable_personalized_insights': true,
    'enable_gemstone_recommendations': true,
    'enable_mantra_recommendations': true,
  };

  // ✅ NEW: Environment-specific URLs
  static String get webSocketUrl {
    if (isProduction) {
      return 'wss://api.astrology.com/ws';
    }
    return 'ws://localhost:8002/ws';
  }

  static String get fileUploadUrl {
    if (isProduction) {
      return 'http://localhost:8002/api/v1/files/upload';
      // return 'https://api.zodira.com/api/v1/files/upload';
    }
    return 'http://localhost:8002/api/v1/files/upload';
  }

  // ✅ NEW: Error Reporting
  static String get sentryDsn =>
      const String.fromEnvironment('SENTRY_DSN', defaultValue: '');

  static bool get enableErrorReporting =>
      const String.fromEnvironment('ENABLE_ERROR_REPORTING',
              defaultValue: 'false')
          .toLowerCase() ==
      'true';

  // ✅ NEW: Push Notifications
  static String get onesignalAppId =>
      const String.fromEnvironment('ONESIGNAL_APP_ID', defaultValue: '');

  static bool get enablePushNotifications =>
      const String.fromEnvironment('ENABLE_PUSH_NOTIFICATIONS',
              defaultValue: 'true')
          .toLowerCase() ==
      'true';

  // ✅ NEW: Social Login Configuration
  static const Map<String, String> socialLoginConfig = {
    'google': 'google_client_id',
    'facebook': 'facebook_app_id',
    'apple': 'apple_service_id',
  };

  // ✅ NEW: Subscription Configuration
  static const Map<String, dynamic> subscriptionConfig = {
    'enable_subscriptions': true,
    'free_tier_limit': 3,
    'premium_features': [
      'unlimited_profiles',
      'advanced_predictions',
      'detailed_charts',
      'marriage_compatibility',
      'ai_insights',
    ],
  };

  // ✅ NEW: Validation helpers
  static bool isValidConfiguration() {
    if (isProduction) {
      return apiBaseUrl.isNotEmpty &&
          googleClientId.isNotEmpty &&
          analyticsKey.isNotEmpty;
    }
    return true; // Development can have default values
  }

  // ✅ NEW: Get configuration summary for debugging
  static Map<String, dynamic> getConfigurationSummary() {
    return {
      'environment': environment,
      'api_base_url': apiBaseUrl,
      'app_version': appVersion,
      'build_number': appBuildNumber,
      'features': {
        'real_astrology': enableRealAstrology,
        'ai_predictions': enableAiPredictions,
        'marriage_compatibility': enableMarriageCompatibility,
        'caching': enableCaching,
        'payments': enablePayments,
        'analytics': enableAnalytics,
      },
      'is_production': isProduction,
      'is_development': isDevelopment,
      'is_testing': isTesting,
    };
  }

  // ✅ NEW: Initialize environment-specific settings
  static Future<void> initialize() async {
    if (enableDebugLogging) {
      developer.log('=== Environment Configuration ===');
      developer.log('Environment: $environment');
      developer.log('API Base URL: $apiBaseUrl');
      developer.log('Real Astrology: $enableRealAstrology');
      developer.log('AI Predictions: $enableAiPredictions');
      developer.log('Caching: $enableCaching');
      developer.log('================================');
    }

    // Validate configuration
    if (!isValidConfiguration()) {
      throw Exception('Invalid environment configuration detected');
    }
  }
}
