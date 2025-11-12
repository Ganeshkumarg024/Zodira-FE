import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Add this import
import 'package:provider/provider.dart';
import 'services/astrology_service.dart';
import 'services/cache_service.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/wallet_provider.dart';
import 'providers/predictions_provider.dart';
import 'providers/marriage_matching_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/active_profile_provider.dart';
import 'views/auth_wrapper.dart';
import 'views/dashboard_view.dart';
import 'views/services_view.dart';
import 'views/wallet_view.dart';
import 'views/profile_view.dart';
import 'views/notifications_view.dart';
import 'views/create_profile_view.dart';
import 'views/profile_view_management.dart';
import 'views/horoscope_report_view.dart';
import 'views/rasi_chart_view.dart';
import 'views/predictions_view.dart';
import 'views/marriage_matching_view.dart';
import 'views/mantra_stotra_view.dart';
import 'views/splash_view.dart';
import 'views/marriage_matching_home_view.dart';
import 'views/marriage_matching_report_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase FIRST
  await Firebase.initializeApp();

  // Initialize cache service
  await CacheService.initialize();

  // Create service instances
  final astrologyService = AstrologyService();

  // Create an AuthProvider instance
  final authProvider = AuthProvider();

  // Create providers with dependencies
  final profileProvider = ProfileProvider();
  final dashboardProvider = DashboardProvider();

  // Run the app, passing the AuthProvider down the widget tree
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: profileProvider),
        ChangeNotifierProvider.value(value: dashboardProvider),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider.value(
            value: PredictionsProvider(astrologyService)),
        ChangeNotifierProvider.value(
            value: MarriageMatchingProvider(astrologyService)),
        // Central active profile state shared across app (restore from cache on launch)
        ChangeNotifierProvider(
            create: (_) => ActiveProfileProvider()..restoreFromCache()),
      ],
      child: const ZodiraApp(),
    ),
  );
}

class ZodiraApp extends StatelessWidget {
  const ZodiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zodira',
      theme: AppTheme.lightTheme,
      home: const SplashView(),
      debugShowCheckedModeBanner: false,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardView());
          case '/services':
            return MaterialPageRoute(builder: (_) => const ServicesView());
          case '/wallet':
            return MaterialPageRoute(builder: (_) => const WalletView());
          case '/profile':
            return MaterialPageRoute(builder: (_) => const ProfileView());
          case '/notifications':
            return MaterialPageRoute(builder: (_) => const NotificationsView());
          case '/create_profile':
            return MaterialPageRoute(builder: (_) => const CreateProfileView());
          case '/profile-management':
            return MaterialPageRoute(
                builder: (_) => const ProfileManagementView());
          case '/horoscope-report':
            final args = settings.arguments;
            Map<String, dynamic> profile = {};
            Map<String, dynamic>? firebaseData;

            if (args is Map<String, dynamic>) {
              profile = (args['profile'] is Map<String, dynamic>)
                  ? (args['profile'] as Map<String, dynamic>)
                  : args;
              if (args['firebaseData'] is Map<String, dynamic>) {
                firebaseData = args['firebaseData'] as Map<String, dynamic>;
              }
            }
            print("profile------$profile");
            return MaterialPageRoute(
                builder: (_) => HoroscopeReportView(profile: profile['id'],firebaseData: firebaseData,));
          case '/rasi-chart':
            final args = settings.arguments;
            Map<String, dynamic> profile = {};
            Map<String, dynamic>? firebaseData;

            if (args is Map<String, dynamic>) {
              profile = (args['profile'] is Map<String, dynamic>)
                  ? (args['profile'] as Map<String, dynamic>)
                  : args;

              // Extract firebaseData if passed
              if (args['firebaseData'] is Map<String, dynamic>) {
                firebaseData = args['firebaseData'] as Map<String, dynamic>;
              }
            }

            return MaterialPageRoute(
              builder: (_) => RasiChartView(profile: profile,
              ),
            );

          case '/predictions':
            final args = settings.arguments;
            Map<String, dynamic> profile = {};
            Map<String, dynamic>? firebaseData;

            if (args is Map<String, dynamic>) {
              profile = (args['profile'] is Map<String, dynamic>)
                  ? (args['profile'] as Map<String, dynamic>)
                  : args;

              // Extract firebaseData if passed
              if (args['firebaseData'] is Map<String, dynamic>) {
                firebaseData = args['firebaseData'] as Map<String, dynamic>;
              }
        }
            return MaterialPageRoute(builder: (_) => PredictionsView(profile: profile['id']));
        // Support both snake_case and kebab-case routes used across the app
          case '/marriage-matching':
            return MaterialPageRoute(
                builder: (_) => const MarriageMatchingHomeView());
          case '/marriage-matching-home':
            return MaterialPageRoute(
                builder: (_) => const MarriageMatchingHomeView());
          case '/marriage-report':
            return MaterialPageRoute(
                builder: (_) => const MarriageMatchingReportView());
          case '/mantra-stotra':
            return MaterialPageRoute(builder: (_) => const MantraStotraView());
          default:
            return MaterialPageRoute(builder: (_) => const AuthWrapper());
        }
      },
    );
  }
}