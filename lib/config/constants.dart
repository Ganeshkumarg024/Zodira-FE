import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AppConstants {
  // App Info
  static const String appName = 'Zodira';

  // API Constants (legacy dev defaults; services should use EnvConfig.apiBaseUrl)
  static String get baseUrl {
    // Web-dev friendly default; for production use EnvConfig.apiBaseUrl via services
    if (kIsWeb) {
      return 'http://localhost:8002';
      // return 'https://zodirabackend-506518268983.asia-east1.run.app';
    }
    // return 'https://zodirabackend-506518268983.asia-east1.run.app';
    return 'http://localhost:8002';
    // For physical devices or different networks, override via --dart-define in EnvConfig
  }

  static const String apiVersion = 'v1';
  static String get apiBaseUrl => '$baseUrl/api/$apiVersion';
  static const Duration apiTimeout = Duration(seconds: 30);

  // ✅ UPDATED: New Authentication Endpoints (legacy v1 API in app)
  static const String authInitiateEndpoint = '/auth/initiate';
  static const String authVerifyOtpEndpoint = '/auth/verify-otp';
  static const String authGoogleLoginEndpoint = '/auth/google/login';

  // ✅ Existing (legacy) user/session endpoints kept for compatibility
  static const String persistentLoginEndpoint = '/users/persistent-login';
  static const String logoutEndpoint = '/auth/logout';
  static const String userSessionsEndpoint = '/users/sessions';

  // ✅ Existing (legacy) profile endpoints kept for compatibility
  static const String userProfilesEndpoint = '/users/profiles';
  static const String userInfoEndpoint = '/users/profiles/';
  static const String userEndpoint = '/users/profiles';
  static const String profileStatusEndpoint = '/users/profiles/';
  static const String userDetailsEndpoint = '/users/user-details';

  // ✅ Existing (legacy) profile subpaths
  static const String generateChartEndpoint = '/generate-chart';
  static const String completeProfileEndpoint = '/';
  static const String profilePredictionsEndpoint = '/predictions';
  static const String refreshPredictionsEndpoint = '/refresh-predictions';

  // ✅ Existing (legacy) marriage endpoints kept for compatibility
  static const String marriageMatchingGenerateEndpoint =
      '/enhanced/marriage-matching/generate';
  static const String marriageMatchingDetailsEndpoint =
      '/enhanced/marriage-matching/';
  static const String profileMarriageMatchesEndpoint = '/marriage-matches';

  // ✅ Enhanced dashboard endpoint (SPEC)
  static const String dashboardEndpoint = '/enhanced/dashboard';

  // ✅ Existing (legacy) AI & Astrology Integration (to be replaced by spec)
  static const String aiPredictionsEndpoint = '/enhanced/profiles';
  // Base path for Enhanced Profile APIs (SPEC)
  static const String enhancedProfilesBase = '/enhanced/profiles/';
  static const String astrologyCalculationsEndpoint =
      '/enhanced/astrology/calculate';

  // ✅ NEW: SPEC-CONFORMANT ENDPOINTS (authoritative)
  static const String predictionsDailyEndpoint = '/predictions/daily';
  static const String predictionsWeeklyEndpoint = '/predictions/weekly';
  static const String predictionsMonthlyEndpoint = '/predictions/monthly';
  static const String predictionsSaveEndpoint = '/predictions/save';
  static const String predictionsSavedEndpoint = '/predictions/saved';

  static const String marriageMatchingEndpoint = '/marriage-matching';

  static const String horoscopeAnalysisEndpoint = '/horoscope/analysis';
  static const String detailedAnalysisEndpoint = '/analysis/detailed';

  static const String astrologersEndpoint = '/astrologers';
  static const String consultationBookEndpoint = '/consultation/book';
  static const String testimonialsEndpoint = '/testimonials';
  static const String validateBirthDetailsEndpoint = '/validate/birth-details';
  static const String luckyNumbersColorsEndpoint = '/lucky/numbers-colors';
  static const String gemstonesRecommendationsEndpoint =
      '/gemstones/recommendations';

  // Payments (spec)
  static const String walletBalanceEndpoint = '/wallet/balance';
  static const String walletAddMoneyEndpoint = '/wallet/add-money';
  static const String paymentProcessEndpoint = '/payment/process';
  static const String walletTransactionsEndpoint = '/wallet/transactions';
  static const String paymentVerifyEndpoint = '/payment/verify';
  static const String paymentMethodsEndpoint = '/payment/methods';
  static const String paymentRefundEndpoint = '/payment/refund';
  static const String servicesPricingEndpoint = '/services/pricing';
  static const String paymentApplyCouponEndpoint = '/payment/apply-coupon';

  // Route Constants
  static const String createProfileRoute = '/create-profile';
  static const String dashboardRoute = '/dashboard';
  static const String predictionsRoute = '/predictions';
  static const String marriageMatchingRoute = '/marriage-matching';
  static const String servicesRoute = '/services';
  static const String walletRoute = '/wallet';
  static const String notificationsRoute = '/notifications';
  static const String detailedAnalysisRoute = '/detailed-analysis';
  static const String horoscopeReportRoute = '/horoscope-report';
  static const String marriageReportRoute = '/marriage-report';
  static const String predictionsReportRoute = '/predictions-report';
  static const String marriageMatchingHomeRoute = '/marriage-matching-home';
  static const String compatibilityReportRoute = '/compatibility-report';
  static const String rasiChartRoute = '/rasi-chart';
  static const String predictionHistoryRoute = '/prediction-history';
}
