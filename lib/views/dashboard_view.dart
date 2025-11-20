import 'package:flutter/material.dart';
import 'package:flutter_dashboard/views/dasha_timeline.dart';
import 'package:flutter_dashboard/views/planetary_strength_analysis.dart';
import 'package:flutter_dashboard/views/predictions_view.dart';
import 'package:flutter_dashboard/views/wallet_view.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'dart:convert';
import 'dart:async';

// Import providers
import '../providers/auth_provider.dart';
import '../providers/predictions_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/active_profile_provider.dart';

// Import services
import '../services/astrology_service.dart';
import '../services/profile_service.dart';
import '../services/storage_service.dart';
import '../services/cache_service.dart';
import '../services/dashboard_extras_service.dart';

// Import widgets
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

// Import theme
import '../theme/app_theme.dart';

// Import config
import '../config/constants.dart';

// Import models
import '../models/dashboard_model.dart';
import '../models/enhanced_profile.dart';
import '../models/extended_dashboard.dart';
import 'compatibility_meter.dart';
import 'detailed_analysis_view.dart';
import 'marriage_matching_home_view.dart';
import 'marriage_matching_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  _DashboardViewState createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView>
    with TickerProviderStateMixin {
  dynamic _dashboard; // Use dynamic to handle new dashboard format
  bool _isLoading = true;
  String? _error;
  bool _isBackgroundRefreshing = false;
  final ScrollController _scrollController = ScrollController();
  double _savedScrollPosition = 0.0;

  // Dashboard extras state
  MoonSummary? _moonSummary;
  ExtendedDashboardData? _extendedData;
  bool _loadingExtras = false;
  List<Map<String, String>>? _planetsRows;
  Map<String, dynamic>? _activeDasha;

  // Overlay analyzing animation state
  late AnimationController _overlayController;
  late Animation<double> _overlayProgress;
  bool _initialLoad = true;

  // Pretty-print dashboard payload for debugging
  void _debugPrintDashboard(dynamic data) {
    try {
      Map<String, dynamic> asMap;
      if (data is Map<String, dynamic>) {
        asMap = data;
      } else {
        try {
          final dynamic dyn = data;
          final maybe = dyn.toJson();
          asMap = maybe is Map<String, dynamic>
              ? maybe
              : {
                  '_type': data.runtimeType.toString(),
                  '_value': data.toString()
                };
        } catch (_) {
          asMap = {
            '_type': data.runtimeType.toString(),
            '_value': data.toString()
          };
        }
      }
      final pretty = const JsonEncoder.withIndent('  ').convert(asMap);
      debugPrint('DASHBOARD DATA:\n$pretty');
    } catch (e) {
      debugPrint('DASHBOARD DATA print error: $e');
    }
  }

  @override
  void initState() {
    super.initState();

    // Analyze overlay animation controller
    _overlayController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _overlayProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _overlayController, curve: Curves.easeInOut),
    );

    _scrollController.addListener(_onScrollPositionChanged);
    _clearOldCachedData(); // Clean up old cached data on startup
    _loadDashboard();
    _startAutoRefresh(); // Start automatic background refresh
    _restoreDashboardState(); // Restore any persisted state
  }

  @override
  void dispose() {
    _saveDashboardState(); // Save state when leaving dashboard
    _scrollController.removeListener(_onScrollPositionChanged);
    _scrollController.dispose();
    _overlayController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);

    try {
      print('DashboardView: Loading real dashboard data...');

      // Try to load cached dashboard data first (multiple fallback levels)
      final cachedDashboard = CacheService.getDashboardData();
      if (cachedDashboard != null) {
        print('DashboardView: Using CacheService dashboard data');
        print(
            'DashboardView: Cached data structure: ${cachedDashboard.runtimeType}');
        print(
            'DashboardView: Cached data keys: ${cachedDashboard is Map ? cachedDashboard.keys.toList() : 'Not a map'}');
        final coerced =
            _coerceToDashboardResponse(cachedDashboard) ?? cachedDashboard;
        setState(() => _dashboard = coerced);
        _debugPrintDashboard(_dashboard);
        // Trigger extras fetch (non-blocking)
        unawaited(_loadExtrasForActiveProfile());
        // Persist first profile for predictions
        await _persistFirstProfileForPredictions(_dashboard);
        // Load fresh data in background
        _loadDashboardInBackground();
      } else {
        // Try SharedPreferences backup if CacheService fails
        final prefsDashboard = await _loadDashboardFromPreferences();
        if (prefsDashboard != null) {
          print('DashboardView: Using SharedPreferences dashboard data');
          final coerced =
              _coerceToDashboardResponse(prefsDashboard) ?? prefsDashboard;
          setState(() => _dashboard = coerced);
          _debugPrintDashboard(_dashboard);
          // Trigger extras fetch (non-blocking)
          unawaited(_loadExtrasForActiveProfile());
          // Persist first profile for predictions
          await _persistFirstProfileForPredictions(_dashboard);
          // Load fresh data in background
          _loadDashboardInBackground();
        } else {
          // No cached data available, load fresh from backend
          print(
              'DashboardView: No cached data available, loading from backend');
          await _loadDashboardFromBackend();
        }
      }
    } catch (e) {
      print('DashboardView: Error loading dashboard: $e');

      // Final fallback: try to load from SharedPreferences if everything else fails
      try {
        final finalFallback = await _loadDashboardFromPreferences();
        if (finalFallback != null) {
          print('DashboardView: Using SharedPreferences as final fallback');
          setState(() => _dashboard = finalFallback);
          _debugPrintDashboard(_dashboard);
          // Trigger extras fetch (non-blocking)
          unawaited(_loadExtrasForActiveProfile());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backend unavailable - Using cached data'),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          setState(() => _error = e.toString());
        }
      } catch (fallbackError) {
        print('DashboardView: All fallback methods failed: $fallbackError');
        setState(() => _error =
            'Unable to load dashboard data. Please check your connection.');
      }
    } finally {
      // Always clear loading state after attempting to load data
      setState(() {
        _isLoading = false;
        _initialLoad = false;
      });
    }
  }

  Future<void> _loadDashboardFromBackend() async {
    try {
      // Try with retry mechanism for better reliability
      final dashboard = await _retryDashboardLoad(3);
      print(
          'DashboardView: Loaded ${dashboard.profiles.length} profiles with real astrology data');

      // Cache the dashboard data in multiple places for redundancy
      await CacheService.setDashboardData(
          dashboard is Map ? dashboard : dashboard.toJson());

      // Also save to SharedPreferences as backup
      await _saveDashboardToPreferences(dashboard);

      // Validate dashboard data before setting state
      if (_isValidDashboardData(dashboard)) {
        setState(() => _dashboard = dashboard);
        _debugPrintDashboard(_dashboard);
        // Trigger extras fetch (non-blocking)
        unawaited(_loadExtrasForActiveProfile());
        // Persist first profile for predictions
        _persistFirstProfileForPredictions(_dashboard);
      } else {
        print('DashboardView: Invalid dashboard data received');
        throw Exception('Invalid dashboard data structure');
      }
    } catch (e) {
      print('DashboardView: Error loading from backend after retries: $e');

      // Try to load from SharedPreferences backup if backend fails
      final cachedDashboard = await _loadDashboardFromPreferences();
      if (cachedDashboard != null) {
        print('DashboardView: Using SharedPreferences backup data');
        setState(() => _dashboard = cachedDashboard);
        _debugPrintDashboard(_dashboard);
        // Trigger extras fetch (non-blocking)
        unawaited(_loadExtrasForActiveProfile());
        // Persist first profile for predictions
        _persistFirstProfileForPredictions(_dashboard);
        // Show user that we're using cached data
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Using cached data - Backend temporarily unavailable'),
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        throw e; // Re-throw if no cached data available
      }
    } finally {
      // Always clear loading state after attempting to load data
      setState(() {
        _isLoading = false;
        _initialLoad = false;
      });
    }
  }

  Future<void> _loadDashboardInBackground() async {
    try {
      // Load fresh data in background without blocking UI
      final dashboard = await ProfileService.getDashboard();

      // Validate the dashboard data before using it
      if (_isValidDashboardData(dashboard)) {
        print(
            'DashboardView: Background refresh loaded ${dashboard.profiles?.length ?? 0} profiles');

        // Update cache and state with fresh data
        await CacheService.setDashboardData(
            dashboard is Map ? dashboard : dashboard.toJson());

        // Also save to SharedPreferences as backup
        await _saveDashboardToPreferences(dashboard);

        setState(() {
          _dashboard = dashboard;
          // Restore scroll position after dashboard is loaded
          _restoreScrollPosition();
        });
        _debugPrintDashboard(dashboard);
        // Trigger extras fetch (non-blocking)
        unawaited(_loadExtrasForActiveProfile());
        // Persist first profile for predictions
        _persistFirstProfileForPredictions(_dashboard);
      } else {
        print(
            'DashboardView: Invalid dashboard data received in background refresh');
        throw Exception('Invalid dashboard data structure');
      }
    } catch (e) {
      print('DashboardView: Background refresh failed: $e');

      // Try to load from SharedPreferences if background refresh fails
      try {
        final cachedDashboard = await _loadDashboardFromPreferences();
        if (cachedDashboard != null && _dashboard == null) {
          print(
              'DashboardView: Using SharedPreferences backup for background refresh');
          setState(() => _dashboard = cachedDashboard);
        }
      } catch (cacheError) {
        print(
            'DashboardView: SharedPreferences backup also failed: $cacheError');
      }
    }
  }

  // Real-time refresh method
  Future<void> _performRealTimeRefresh() async {
    if (_isBackgroundRefreshing)
      return; // Prevent multiple simultaneous refreshes

    setState(() => _isBackgroundRefreshing = true);

    try {
      print('DashboardView: Starting real-time refresh...');

      // Load fresh data in background
      await _loadDashboardInBackground();

      print('DashboardView: Real-time refresh completed successfully');
    } catch (e) {
      print('DashboardView: Real-time refresh failed: $e');
    } finally {
      setState(() => _isBackgroundRefreshing = false);
    }
  }

  // Auto-refresh timer
  void _startAutoRefresh() {
    // Refresh every 5 minutes
    Future.delayed(const Duration(minutes: 5), () {
      if (mounted && !_isBackgroundRefreshing) {
        _performRealTimeRefresh();
        _startAutoRefresh(); // Schedule next refresh
      }
    });
  }

  // Load dashboard extras (Moon/Sun summary, Planets table, Active Dasha) without blocking UI
  Future<void> _loadExtrasForActiveProfile() async {
    try {
      final List? profiles = _safeGetProfiles(_dashboard);
      if (profiles == null || profiles.isEmpty) return;

      final activeProvider = Provider.of<ActiveProfileProvider>(context, listen: false);
      String? activeId = activeProvider.activeProfileId;

      String? profileId;
      if (activeId != null && activeId.isNotEmpty) {
        for (final p in profiles) {
          try {
            final pid = (p is Map)
                ? (p['id']?.toString() ?? '')
                : ((p as dynamic).id?.toString() ?? '');
            if (pid == activeId) {
              profileId = pid;
              break;
            }
          } catch (_) {}
        }
        profileId ??= activeId;
      } else {
        final first = profiles.first;
        profileId = (first is Map)
            ? (first['id']?.toString() ?? '')
            : ((first as dynamic).id?.toString() ?? '');
      }
      if (profileId == null || profileId.isEmpty) return;

      setState(() {
        _loadingExtras = true;
      });

      // TRY FIREBASE FIRST - This is the main change
      Map<String, dynamic>? dashaAndHouse;
      try {
        final userId = Provider.of<AuthProvider>(context, listen: false).userId;
        if (userId != null && userId.isNotEmpty) {
          dashaAndHouse = await DashboardExtrasService.getDashaAndHouseFromFirebase(profileId, userId);
          if (dashaAndHouse != null) {
            debugPrint('Successfully loaded dasha and house from Firebase');
          } else {
            debugPrint('No data found in Firebase, trying API...');
          }
        } else {
          debugPrint('No user ID available for Firebase fetch');
        }
      } catch (e) {
        debugPrint('Error loading from Firebase: $e');
      }

      // If Firebase fails, try the API (but it's giving 404)
      if (dashaAndHouse == null) {
        try {
          final full = await DashboardExtrasService.loadExtrasFull(profileId);
          if (full != null) {
            dashaAndHouse = DashboardExtrasService.parseCurrentDashaAndHouse(
                full['extras'] is Map ? Map<String, dynamic>.from(full['extras']) : full
            );
          }
        } catch (e) {
          debugPrint('API also failed: $e');
        }
      }

      // Extended dashboard data for tags (keep this for other data)
      ExtendedDashboardData? extended;
      try {
        extended = await AstrologyService.getExtendedDashboard(profileId);
      } catch (e) {
        debugPrint('Failed to load extended data: $e');
      }

      final backendSummary = await DashboardExtrasService.loadMoonSummary(profileId);

      // Build a deterministic MoonSummary
      MoonSummary? normalizedSummary = backendSummary;
      if (extended != null) {
        try {
          normalizedSummary = DashboardExtrasService.fromExtended(
            extended,
            fallback: backendSummary,
          );
        } catch (_) {}
      }

      final List<Map<String, String>>? rows = []; // We're not using planets rows for now

      debugPrint('ExtendedDashboardData => $extended');
      debugPrint('MoonSummary (backend) => $backendSummary');
      debugPrint('MoonSummary (normalized) => $normalizedSummary');
      debugPrint('DashboardView: Dasha and House from Firebase => ${dashaAndHouse != null ? jsonEncode(dashaAndHouse) : 'null'}');

      if (!mounted) return;
      setState(() {
        _moonSummary = normalizedSummary;
        _extendedData = extended;
        _planetsRows = rows;
        _activeDasha = dashaAndHouse; // This now contains both dasha and house info from Firebase
        _loadingExtras = false;
      });
    } catch (e) {
      debugPrint('_loadExtrasForActiveProfile error: $e');
      if (!mounted) return;
      setState(() {
        _loadingExtras = false;
      });
    }
  }

  // Save dashboard state for persistence
  void _saveDashboardState() {
    try {
      if (_dashboard != null) {
        // Save current dashboard data to cache with longer expiry for persistence
        CacheService.set(
          'dashboard_persistence',
          _dashboard is Map<String, dynamic>
              ? _dashboard
              : (_dashboard is DashboardResponse
                  ? (_dashboard as DashboardResponse).toJson()
                  : _dashboard),
          expiry: const Duration(hours: 2),
        );

        // Save scroll position
        _savedScrollPosition = _scrollController.position.pixels;
        CacheService.set('dashboard_scroll_position', _savedScrollPosition,
            expiry: const Duration(hours: 2));

        print('DashboardView: Dashboard state saved for persistence');
      }
    } catch (e) {
      print('DashboardView: Error saving dashboard state: $e');
    }
  }

  // Restore dashboard state from persistence
  void _restoreDashboardState() {
    try {
      final persistedDashboard = CacheService.get('dashboard_persistence');
      if (persistedDashboard != null && _dashboard == null) {
        final coerced = _coerceToDashboardResponse(persistedDashboard) ??
            persistedDashboard;
        setState(() => _dashboard = coerced);
        print('DashboardView: Dashboard state restored from persistence');
      }

      // Restore scroll position
      final savedPosition = CacheService.get('dashboard_scroll_position');
      if (savedPosition != null && savedPosition is double) {
        _savedScrollPosition = savedPosition;
        print('DashboardView: Scroll position restored: $_savedScrollPosition');
      }
    } catch (e) {
      print('DashboardView: Error restoring dashboard state: $e');
    }
  }

  // Restore scroll position after frame is built
  void _restoreScrollPosition() {
    if (_savedScrollPosition > 0.0 && _scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(_savedScrollPosition);
        }
      });
    }
  }

  // Save dashboard data to SharedPreferences as backup
  Future<void> _saveDashboardToPreferences(dynamic dashboard) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataToSave = dashboard is Map<String, dynamic>
          ? dashboard
          : (dashboard is DashboardResponse ? dashboard.toJson() : dashboard);
      final dashboardJson = json.encode(dataToSave);
      await prefs.setString('cached_dashboard_data', dashboardJson);
      await prefs.setString(
          'cached_dashboard_timestamp', DateTime.now().toIso8601String());
      print('DashboardView: Dashboard data saved to SharedPreferences');
    } catch (e) {
      print('DashboardView: Error saving dashboard to preferences: $e');
    }
  }

  // Load dashboard data from SharedPreferences backup
  Future<dynamic> _loadDashboardFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dashboardJson = prefs.getString('cached_dashboard_data');
      final timestampString = prefs.getString('cached_dashboard_timestamp');

      if (dashboardJson != null && timestampString != null) {
        final timestamp = DateTime.parse(timestampString);
        // Use cached data if it's less than 24 hours old
        if (DateTime.now().difference(timestamp).inHours < 24) {
          final decoded = json.decode(dashboardJson);

          // Validate the cached data before returning it
          if (_isValidDashboardData(decoded)) {
            final coerced = _coerceToDashboardResponse(decoded) ?? decoded;
            print(
                'DashboardView: Loaded dashboard from SharedPreferences backup');
            return coerced;
          } else {
            print('DashboardView: Cached dashboard data is invalid, removing');
            await prefs.remove('cached_dashboard_data');
            await prefs.remove('cached_dashboard_timestamp');
          }
        } else {
          // Cached data is too old, remove it
          await prefs.remove('cached_dashboard_data');
          await prefs.remove('cached_dashboard_timestamp');
          print('DashboardView: Cached dashboard data expired, removed');
        }
      }
    } catch (e) {
      print('DashboardView: Error loading dashboard from preferences: $e');
      // If there's any error, clear the corrupted cache
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('cached_dashboard_data');
        await prefs.remove('cached_dashboard_timestamp');
      } catch (clearError) {
        print('DashboardView: Error clearing corrupted cache: $clearError');
      }
    }
    return null;
  }

  // Clear old cached dashboard data
  Future<void> _clearOldCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestampString = prefs.getString('cached_dashboard_timestamp');

      if (timestampString != null) {
        final timestamp = DateTime.parse(timestampString);
        // Clear cache if older than 48 hours
        if (DateTime.now().difference(timestamp).inHours > 48) {
          await prefs.remove('cached_dashboard_data');
          await prefs.remove('cached_dashboard_timestamp');
          print('DashboardView: Old cached dashboard data cleared');
        }
      }
    } catch (e) {
      print('DashboardView: Error clearing old cached data: $e');
    }
  }

  // Retry mechanism for failed backend requests
  Future<dynamic> _retryDashboardLoad(int maxRetries) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print(
            'DashboardView: Attempting to load dashboard (attempt $attempt/$maxRetries)');
        return await ProfileService.getDashboard();
      } catch (e) {
        print('DashboardView: Attempt $attempt failed: $e');
        if (attempt < maxRetries) {
          // Wait before retrying (exponential backoff)
          await Future.delayed(Duration(seconds: attempt * 2));
        }
      }
    }
    throw Exception('Failed to load dashboard after $maxRetries attempts');
  }

  // Validate dashboard data structure
  bool _isValidDashboardData(dynamic dashboard) {
    try {
      if (dashboard == null) return false;

      // Typed response from backend
      if (dashboard is DashboardResponse) {
        // Basic sanity checks
        return dashboard.profiles.isNotEmpty ||
            dashboard.userInfo.displayName.isNotEmpty;
      }

      // Map-based cached data
      if (dashboard is Map<String, dynamic>) {
        // Should have at least userInfo or profiles
        return dashboard.containsKey('userInfo') ||
            dashboard.containsKey('user_info') ||
            dashboard.containsKey('profiles');
      }

      return false;
    } catch (e) {
      print('DashboardView: Error validating dashboard data: $e');
      return false;
    }
  }

  // Safe access to dashboard properties with null checks
  dynamic _safeDashboardAccess(dynamic dashboard, String key) {
    try {
      if (dashboard == null) return null;
      if (dashboard is Map<String, dynamic>) {
        return dashboard[key];
      }
      return null;
    } catch (e) {
      print('DashboardView: Error accessing dashboard property $key: $e');
      return null;
    }
  }

  // Coerce any dynamic dashboard into a typed DashboardResponse when possible
  DashboardResponse? _coerceToDashboardResponse(dynamic data) {
    try {
      if (data is DashboardResponse) return data;
      if (data is Map<String, dynamic>) {
        return DashboardResponse.fromJson(data);
      }
      return null;
    } catch (e) {
      print('DashboardView: Error coercing dashboard data: $e');
      return null;
    }
  }

  // Safe access to nested dashboard properties
  List<dynamic>? _safeGetProfiles(dynamic dashboard) {
    try {
      if (dashboard is DashboardResponse) {
        return dashboard.profiles;
      }
      final profiles = _safeDashboardAccess(dashboard, 'profiles');
      if (profiles is List) {
        return profiles;
      }
      return null;
    } catch (e) {
      print('DashboardView: Error accessing profiles: $e');
      return null;
    }
  }

  // Safe access to marriage matches in either typed or map-based dashboard
  List<dynamic>? _safeGetMarriageMatches(dynamic dashboard) {
    try {
      if (dashboard is DashboardResponse) {
        return dashboard.marriageMatches;
      }
      final mm = _safeDashboardAccess(dashboard, 'marriage_matches') ??
          _safeDashboardAccess(dashboard, 'marriageMatches');
      if (mm is List) return mm;
      return null;
    } catch (e) {
      print('DashboardView: Error accessing marriage matches: $e');
      return null;
    }
  }

  // Safe access to summary from dashboard
  dynamic _safeGetSummary(dynamic dashboard) {
    try {
      if (dashboard is DashboardResponse) {
        return dashboard.summary;
      }
      return _safeDashboardAccess(dashboard, 'summary');
    } catch (e) {
      return null;
    }
  }

  // Normalize a compatibility value into a 0..1 ratio
  double _normalizeCompatibilityValue(dynamic value) {
    try {
      if (value == null) return 0.0;
      double v;
      if (value is num) {
        v = value.toDouble();
      } else {
        v = double.tryParse(value.toString()) ?? 0.0;
      }
      if (v > 1.0) {
        // Treat as percentage 0..100
        return (v.clamp(0.0, 100.0)) / 100.0;
      } else if (v >= 0.0) {
        // Already in 0..1
        return v.clamp(0.0, 1.0);
      } else {
        return 0.0;
      }
    } catch (_) {
      return 0.0;
    }
  }

  // Extract a normalized 0..1 ratio from a single match item
  double _extractMatchRatio(dynamic match) {
    try {
      if (match == null) return 0.0;
      if (match is Map) {
        final c = match['compatibility_score'] ??
            match['compatibilityScore'] ??
            match['compatibility_percentage'] ??
            match['compatibilityPercentage'];
        if (c != null) return _normalizeCompatibilityValue(c);
        final overall = match['overall_score'] ?? match['overallScore'];
        if (overall != null) {
          final d = overall is num
              ? overall.toDouble()
              : (double.tryParse(overall.toString()) ?? 0.0);
          return (d / 36.0).clamp(0.0, 1.0);
        }
        return 0.0;
      } else {
        // typed object
        final dyn = match as dynamic;
        try {
          final c = dyn.compatibilityScore;
          return _normalizeCompatibilityValue(c);
        } catch (_) {
          try {
            final os = dyn.overallScore;
            final d = (os is num) ? os.toDouble() : 0.0;
            return (d / 36.0).clamp(0.0, 1.0);
          } catch (_) {
            return 0.0;
          }
        }
      }
    } catch (_) {
      return 0.0;
    }
  }

  // Extract a user-friendly overall match label from a match item
  String _extractOverallMatchLabel(dynamic match) {
    try {
      if (match == null) return 'Overall';
      if (match is Map) {
        return (match['overall_match'] ?? match['overallMatch'] ?? 'Overall')
            .toString();
      } else {
        final dyn = match as dynamic;
        return (dyn.overallMatch?.toString() ?? 'Overall');
      }
    } catch (_) {
      return 'Overall';
    }
  }

  // Get average compatibility ratio (0..1) from the dashboard summary when available
  double _getSummaryAverageCompatibilityRatio(dynamic dashboard) {
    try {
      final summary = _safeGetSummary(dashboard);
      if (summary == null) return 0.0;
      if (summary is Map) {
        final v =
            summary['average_compatibility'] ?? summary['averageCompatibility'];
        return _normalizeCompatibilityValue(v);
      } else {
        final dyn = summary as dynamic;
        return _normalizeCompatibilityValue(dyn.averageCompatibility);
      }
    } catch (_) {
      return 0.0;
    }
  }

  // Persist first profile into StorageService for predictions flow
  Future<void> _persistFirstProfileForPredictions(dynamic dashboard) async {
    try {
      final profiles = _safeGetProfiles(dashboard);
      if (profiles != null && profiles.isNotEmpty) {
        final first = profiles.first;
        Map<String, dynamic>? profileMap;
        if (first is Map<String, dynamic>) {
          profileMap = first;
        } else {
          final dynamic dyn = first;
          try {
            profileMap = (dyn as dynamic).toJson() as Map<String, dynamic>;
          } catch (_) {
            profileMap = null;
          }
        }
        if (profileMap != null) {
          await StorageService.saveUserProfileData(profileMap);
          // Debug trace
          print('DashboardView: Persisted first profile for predictions cache');
        }
      }
    } catch (e) {
      print('DashboardView: Error persisting profile for predictions: $e');
    }
  }

  // Handle scroll position changes
  void _onScrollPositionChanged() {
    if (_scrollController.hasClients) {
      _savedScrollPosition = _scrollController.position.pixels;
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
        'DashboardView: build() called - _isLoading: $_isLoading, _dashboard: ${_dashboard == null ? 'null' : 'not null'}, _error: $_error');
    final authProvider = Provider.of<AuthProvider>(context);
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final userProfile = authProvider.userProfile;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;
    final horizontalPadding =
        isSmallScreen ? (isVerySmallScreen ? 12.0 : 16.0) : 24.0;

    // Determine active profile ID
    String? profileId;
    final List? profiles = _safeGetProfiles(_dashboard);
    if (profiles != null && profiles.isNotEmpty) {
      final activeProvider = Provider.of<ActiveProfileProvider>(context, listen: false);
      String? activeId = activeProvider.activeProfileId;

      if (activeId != null && activeId.isNotEmpty) {
        for (final p in profiles) {
          try {
            final pid = (p is Map) ? (p['id']?.toString() ?? '') : ((p as dynamic).id?.toString() ?? '');
            if (pid == activeId) {
              profileId = pid;
              break;
            }
          } catch (_) {}
        }
        profileId ??= activeId;
      }
      profileId ??= (profiles.first is Map) ? (profiles.first['id']?.toString() ?? '') : ((profiles.first as dynamic).id?.toString() ?? '');
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(
        children: [
          userProfile == null
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Error: $_error'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadDashboard,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          _buildHeader(context, userProfile),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: horizontalPadding),
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                _buildProfileSummary(context, userProfile),
                                const SizedBox(height: 16),
                                // // Dynamic Moon/Sun summary (fallback-safe)
                                // (() {
                                //   if (_loadingExtras) {
                                //     return const SizedBox.shrink();
                                //   }
                                //   final rows = _planetsRows ??
                                //       const <Map<String, String>>[];
                                //   Map<String, String>? sel;
                                //   try {
                                //     sel = rows.firstWhere((e) =>
                                //         (e['planet'] ?? '').toLowerCase() ==
                                //         'moon');
                                //   } catch (_) {}
                                //   if (sel == null) {
                                //     try {
                                //       sel = rows.firstWhere((e) =>
                                //           (e['planet'] ?? '').toLowerCase() ==
                                //           'sun');
                                //     } catch (_) {}
                                //   }
                                //   sel ??= rows.isNotEmpty ? rows.first : null;

                                //   final planet = sel?['planet'] ?? 'Moon';
                                //   final sign = sel?['sign'] ??
                                //       (_extendedData?.moonSignName ??
                                //           _moonSummary?.moonSign ??
                                //           '-');
                                //   final nak = sel?['nakshatra'] ??
                                //       (_extendedData?.nakshatraWithPada ??
                                //           (_moonSummary?.nakshatra ?? '-'));
                                //   final lord = sel?['signLord'] ??
                                //       (_extendedData?.rulingPlanet ??
                                //           _moonSummary?.rulingPlanet ??
                                //           '-');
                                //   final house = sel?['house'] ??
                                //       (_extendedData?.moonHouse ??
                                //           _moonSummary?.house ??
                                //           '-');
                                //   final retro = sel?['retrograde'] ??
                                //       (_moonSummary?.retrograde ?? 'No');

                                //   final title =
                                //       '$planet in $sign (${nak == '-' ? 'Nakshatra -' : nak}), ruled by $lord.';

                                //   return Container(
                                //     width: double.infinity,
                                //     padding: const EdgeInsets.all(16),
                                //     decoration: BoxDecoration(
                                //       color: Colors.white,
                                //       borderRadius: BorderRadius.circular(16),
                                //       boxShadow: [
                                //         BoxShadow(
                                //           color: Colors.grey.withOpacity(0.1),
                                //           blurRadius: 10,
                                //           offset: const Offset(0, 2),
                                //         )
                                //       ],
                                //     ),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children: [
                                //         const Text(
                                //           'Lunar/Solar Summary',
                                //           style: TextStyle(
                                //             fontSize: 16,
                                //             fontWeight: FontWeight.bold,
                                //             color: Color(0xFF2D3748),
                                //           ),
                                //         ),
                                //         const SizedBox(height: 8),
                                //         Text(
                                //           title,
                                //           style: TextStyle(
                                //             fontSize: 13,
                                //             color: Colors.grey.shade700,
                                //           ),
                                //         ),
                                //         const SizedBox(height: 10),
                                //         Row(
                                //           children: [
                                //             _buildTag('House: $house',
                                //                 const Color(0xFF6C63FF)),
                                //             const SizedBox(width: 8),
                                //             _buildTag('Retrograde: $retro',
                                //                 const Color(0xFFEF4444)),
                                //           ],
                                //         ),
                                //       ],
                                //     ),
                                //   );
                                // })(),
                                // const SizedBox(height: 16),
                                // // Dynamic Planets Table (no hardcoding, skip missing)
                                // if ((_planetsRows?.isNotEmpty ?? false))
                                //   Container(
                                //     width: double.infinity,
                                //     padding: const EdgeInsets.all(16),
                                //     decoration: BoxDecoration(
                                //       color: Colors.white,
                                //       borderRadius: BorderRadius.circular(16),
                                //       boxShadow: [
                                //         BoxShadow(
                                //           color: Colors.grey.withOpacity(0.1),
                                //           blurRadius: 10,
                                //           offset: const Offset(0, 2),
                                //         )
                                //       ],
                                //     ),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children: [
                                //         const Text(
                                //           'Planets',
                                //           style: TextStyle(
                                //             fontSize: 16,
                                //             fontWeight: FontWeight.bold,
                                //             color: Color(0xFF2D3748),
                                //           ),
                                //         ),
                                //         const SizedBox(height: 12),
                                //         SingleChildScrollView(
                                //           scrollDirection: Axis.horizontal,
                                //           child: DataTable(
                                //             columns: const [
                                //               DataColumn(label: Text('Planet')),
                                //               DataColumn(label: Text('Sign')),
                                //               DataColumn(
                                //                   label: Text('Sign Lord')),
                                //               DataColumn(label: Text('House')),
                                //               DataColumn(
                                //                   label: Text('Retrograde')),
                                //               DataColumn(
                                //                   label: Text('Nakshatra')),
                                //             ],
                                //             rows: (_planetsRows ?? const [])
                                //                 .map(
                                //                   (r) => DataRow(
                                //                     cells: [
                                //                       DataCell(Text(
                                //                           r['planet'] ?? '-')),
                                //                       DataCell(Text(
                                //                           r['sign'] ?? '-')),
                                //                       DataCell(Text(
                                //                           r['signLord'] ??
                                //                               '-')),
                                //                       DataCell(Text(
                                //                           r['house'] ?? '-')),
                                //                       DataCell(Text(
                                //                           r['retrograde'] ??
                                //                               'No')),
                                //                       DataCell(Text(
                                //                           r['nakshatra'] ??
                                //                               '-')),
                                //                     ],
                                //                   ),
                                //                 )
                                //                 .toList(),
                                //           ),
                                //         ),
                                //       ],
                                //     ),
                                //   ),
                                // const SizedBox(height: 16),
                                // // Active Dasha Periods (current Maha & Antar)
                                // if (_activeDasha != null)
                                //   Container(
                                //     width: double.infinity,
                                //     padding: const EdgeInsets.all(16),
                                //     decoration: BoxDecoration(
                                //       color: Colors.white,
                                //       borderRadius: BorderRadius.circular(16),
                                //       boxShadow: [
                                //         BoxShadow(
                                //           color: Colors.grey.withOpacity(0.1),
                                //           blurRadius: 10,
                                //           offset: const Offset(0, 2),
                                //         )
                                //       ],
                                //     ),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children: [
                                //         const Text(
                                //           'Active Dasha',
                                //           style: TextStyle(
                                //             fontSize: 16,
                                //             fontWeight: FontWeight.bold,
                                //             color: Color(0xFF2D3748),
                                //           ),
                                //         ),
                                //         const SizedBox(height: 8),
                                //         Text(
                                //           (() {
                                //             final m =
                                //                 _activeDasha?['maha'] as Map?;
                                //             final name =
                                //                 m?['name']?.toString() ?? '-';
                                //             final s =
                                //                 m?['start']?.toString() ?? '-';
                                //             final e =
                                //                 m?['end']?.toString() ?? '-';
                                //             return 'Maha Dasha: $name ($s → $e)';
                                //           })(),
                                //           style: TextStyle(
                                //             fontSize: 13,
                                //             color: Colors.grey.shade700,
                                //           ),
                                //         ),
                                //         if ((_activeDasha?['antar'] as Map?) !=
                                //             null) ...[
                                //           const SizedBox(height: 6),
                                //           Text(
                                //             (() {
                                //               final a = _activeDasha?['antar']
                                //                   as Map?;
                                //               final name =
                                //                   a?['name']?.toString() ?? '-';
                                //               final s =
                                //                   a?['start']?.toString() ??
                                //                       '-';
                                //               final e =
                                //                   a?['end']?.toString() ?? '-';
                                //               return 'Antar Dasha: $name ($s → $e)';
                                //             })(),
                                //             style: TextStyle(
                                //               fontSize: 13,
                                //               color: Colors.grey.shade700,
                                //             ),
                                //           ),
                                //         ],
                                //       ],
                                //     ),
                                //   ),
                                // const SizedBox(height: 24),
                                _buildAstrologicalCharts(context),
                                const SizedBox(height: 24),
                                CompatibilityMeter(profile: profileId ?? ''),
                                const SizedBox(height: 24),
                                PlanetaryStrengthAnalysis(profile: profileId ?? ''),
                                const SizedBox(height: 24),
                                _buildQuickActions(context,profileId),
                                SizedBox(height: screenHeight * 0.02),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
          if (_isLoading && _initialLoad)
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFCD34D),
                      Color(0xFFF59E0B),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _overlayController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _overlayController.value * 2 * 3.14159,
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 80,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Wait a sec...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Analyzing your cosmic data',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AnimatedBuilder(
                        animation: _overlayProgress,
                        builder: (context, child) {
                          return Container(
                            width: 220,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _overlayProgress.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFE082),
                                      Color(0xFFFFA726),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, profileId),
      floatingActionButton: FloatingActionButton(
        onPressed: _isBackgroundRefreshing ? null : _performRealTimeRefresh,
        tooltip: _isBackgroundRefreshing
            ? 'Refreshing Data...'
            : 'Refresh Real Astrology Data',
        backgroundColor:
            _isBackgroundRefreshing ? Colors.grey : const Color(0xFFFFA726),
        child: _isBackgroundRefreshing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, userProfile) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFCD34D),
            Color(0xFFF59E0B),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Top row with profile and action icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Profile section
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: isVerySmallScreen ? 48 : 56,
                          height: isVerySmallScreen ? 48 : 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipOval(
                            child: Image.network(
                              'https://images.unsplash.com/photo-1494790108755-2616b612b05b?w=150',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.white.withOpacity(0.3),
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: isVerySmallScreen ? 24 : 28,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good Morning',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isVerySmallScreen ? 12 : 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                (Provider.of<ActiveProfileProvider>(context,
                                                listen: false)
                                            .activeProfileSnapshot?['name']
                                        as String?) ??
                                    (_dashboard?.profiles?.isNotEmpty == true
                                        ? (_dashboard.profiles.first.name
                                                ?.toString() ??
                                            userProfile.displayName)
                                        : userProfile.displayName),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isVerySmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Action icons
                  Row(
                    children: [
                      // Notifications with badge
                      Stack(
                        children: [
                          Container(
                            width: isVerySmallScreen ? 40 : 48,
                            height: isVerySmallScreen ? 40 : 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: IconButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/notifications');
                              },
                              icon: Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: isVerySmallScreen ? 20 : 24,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      // Profile management
                      Container(
                        width: isVerySmallScreen ? 40 : 48,
                        height: isVerySmallScreen ? 40 : 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/profile-management');
                          },
                          icon: Icon(
                            Icons.people_outline,
                            color: Colors.white,
                            size: isVerySmallScreen ? 20 : 24,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Today's Fortune section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Fortune",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isVerySmallScreen ? 14 : 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                Icons.star,
                                color: index < 4
                                    ? const Color(0xFFFEF08A)
                                    : Colors.white.withOpacity(0.3),
                                size: isVerySmallScreen ? 14 : 16,
                              );
                            }),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '4.2/5',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isVerySmallScreen ? 18 : 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _extendedData?.moonSignName ??
                                    _moonSummary?.moonSign ??
                                    (_dashboard?.profiles?.isNotEmpty == true
                                        ? (_dashboard.profiles.first.moonSign
                                                ?.toString() ??
                                            'Calculating...')
                                        : 'Calculating...'),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isVerySmallScreen ? 16 : 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: isVerySmallScreen ? 20 : 24,
                                height: isVerySmallScreen ? 20 : 24,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text(
                                    '♌',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your Sign',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isVerySmallScreen ? 12 : 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSummary(BuildContext context, userProfile) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;
    final List? profiles = _safeGetProfiles(_dashboard);

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: isVerySmallScreen ? 64 : 80,
                height: isVerySmallScreen ? 64 : 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA726), Color(0xFFFF8A50)],
                  ),
                  border: Border.all(color: Colors.orange.shade300, width: 2),
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://images.unsplash.com/photo-1494790108755-2616b612b05b?w=150',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.shade200,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: isVerySmallScreen ? 32 : 40,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (Provider.of<ActiveProfileProvider>(context,
                                  listen: false)
                              .activeProfileSnapshot?['name'] as String?) ??
                          (_dashboard?.profiles?.isNotEmpty == true
                              ? (_dashboard.profiles.first.name?.toString() ??
                                  userProfile.displayName)
                              : userProfile.displayName),
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Text(
                    //   userProfile.email ?? '',
                    //   style: TextStyle(
                    //     fontSize: isVerySmallScreen ? 12 : 14,
                    //     color: const Color(0xFF718096),
                    //   ),
                    // ),
                    // const SizedBox(height: 12),

                    Wrap(
                      // spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (profiles != null && profiles.isNotEmpty) ...[
                          // // Sun sign (name + number)

                          // _buildTag(
                          //   [
                          //     'Sun:',
                          //     (_extendedData?.sunSignName ??
                          //             profiles.first.zodiacSign ??
                          //             'Calculating...')
                          //         .toString(),
                          //     if (_extendedData?.sunSignNumber != null)
                          //       '(${_extendedData!.sunSignNumber})',
                          //   ].join(' '),
                          //   const Color(0xFFFFA726),
                          // ),
                          // Moon sign (name + number)
                          // Moon sign from Firebase
                          _buildTag(
                            [
                              'Moon:',
                              (() {
                                // Try Firebase first
                                if (_activeDasha != null && _activeDasha!['moonData'] != null) {
                                  final moonData = Map<String, dynamic>.from(_activeDasha!['moonData']);
                                  final moonSign = moonData['sign']?.toString();
                                  if (moonSign != null && moonSign.isNotEmpty && moonSign != '-') {
                                    return moonSign;
                                  }
                                }

                                // Fallback to existing logic
                                return (_extendedData?.moonSignName ??
                                    _moonSummary?.moonSign ??
                                    profiles.first.moonSign ??
                                    'checking...')
                                    .toString();
                              })(),
                              if (_extendedData?.moonSignNumber != null)
                                '(${_extendedData!.moonSignNumber})',
                            ].join(' '),
                            const Color(0xFF3B82F6),
                          ),

// Ascendant from Firebase
                          _buildTag(
                            [
                              'Asc:',
                              (() {
                                // Try Firebase first
                                if (_activeDasha != null && _activeDasha!['ascendantData'] != null) {
                                  final ascData = Map<String, dynamic>.from(_activeDasha!['ascendantData']);
                                  final ascSign = ascData['sign']?.toString();
                                  if (ascSign != null && ascSign.isNotEmpty && ascSign != '-') {
                                    final ascHouse = ascData['house']?.toString();
                                    return ascHouse != null && ascHouse.isNotEmpty && ascHouse != '-'
                                        ? ascSign
                                // ? '$ascSign ($ascHouse)'
                                        : ascSign;
                                  }
                                }

                                // Fallback to existing logic
                                String? pickValid(String? s) {
                                  if (s == null) return null;
                                  final v = s.trim();
                                  if (v.isEmpty) return null;
                                  final low = v.toLowerCase();
                                  if (low == 'unknown' || v == '-') return null;
                                  return v;
                                }

                                String ascName = pickValid(_extendedData?.ascendantName) ??
                                    pickValid(profiles.first.ascendant?.toString()) ??
                                    'Calculating...';

                                final ascNum = _extendedData?.ascendantNumber;
                                return ascNum != null ? '$ascName ($ascNum)' : ascName;
                              })(),
                            ].join(' '),
                            const Color(0xFF10B981),
                          ),

// Nakshatra from Firebase
                          _buildTag(
                            [
                              'Nakshatra:',
                              (() {
                                // Try Firebase first
                                if (_activeDasha != null && _activeDasha!['moonData'] != null) {
                                  final moonData = Map<String, dynamic>.from(_activeDasha!['moonData']);
                                  final nakshatra = moonData['nakshatra']?.toString();
                                  if (nakshatra != null && nakshatra.isNotEmpty && nakshatra != '-') {
                                    return nakshatra;
                                  }
                                }

                                // Fallback to existing logic
                                return _extendedData?.nakshatra != null
                                    ? (_extendedData!.pada != null
                                    ? '${_extendedData!.nakshatra} (Pada ${_extendedData!.pada})'
                                    : _extendedData!.nakshatra)
                                    : (_moonSummary?.nakshatra ?? (profiles.first.nakshatra ?? 'Calculating...'));
                              })(),
                            ].join(' '),
                            const Color(0xFF9F7AEA),
                          ),

                          if ((_extendedData?.currentDasha ?? '')
                              .toString()
                              .isNotEmpty)
                            _buildTag(
                              'Dasha: ${_extendedData!.currentDasha}',
                              const Color(0xFFEF4444),
                            ),
                        ] else ...[
                          _buildTag('No Profile', const Color(0xFFFFA726)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.cake,
                    title: 'Birth Details',
                    subtitle: _dashboard?.profiles.isNotEmpty == true
                        ? '${_dashboard.profiles.first.birthDate} ${_dashboard.profiles.first.birthTime}'
                        : 'No Profile',
                    detail: _dashboard?.profiles.isNotEmpty == true
                        ? _dashboard.profiles.first.birthPlace ??
                            'Unknown Place'
                        : 'Create Profile',
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFA726), Color(0xFFFF8A50)],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.star,
                    title: 'Real Astrology',
                    subtitle: _dashboard?.profiles.isNotEmpty == true
                        ? (_dashboard.profiles.first.zodiacSign ??
                            'Calculating...')
                        : 'No Data',
                    detail: _dashboard?.profiles.isNotEmpty == true
                        ? (_dashboard
                                .profiles.first.astrologyCalculationMethod ??
                            'Calculating...')
                        : 'Create Profile',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF9F7AEA)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                    child: _buildStatCard(
                        _getHousePosition(),
                        'House\nPosition')),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatCard(
                        _getRulingPlanet(),
                        'Ruling\nPlanet')),
              ],
            ),
          ),
        ],
      ),
    );
  }
  String _getHousePosition() {
    try {
      if (_activeDasha != null && _activeDasha!['housePosition'] != null) {
        final house = _activeDasha!['housePosition'].toString();
        if (house.isNotEmpty && house != '-') {
          return house;
        }
      }

      final houseFromExtended = _extendedData?.moonHouse;
      if (houseFromExtended != null && houseFromExtended.isNotEmpty && houseFromExtended != '-') {
        return houseFromExtended;
      }

      final houseFromMoon = _moonSummary?.house;
      if (houseFromMoon != null && houseFromMoon.isNotEmpty && houseFromMoon != '-') {
        return houseFromMoon;
      }

      return '-';
    } catch (e) {
      return '-';
    }
  }

  String _getRulingPlanet() {
    try {
      if (_activeDasha != null && _activeDasha!['currentDasha'] != null) {
        final dasha = _activeDasha!['currentDasha'] as Map<String, dynamic>;
        return dasha['display']?.toString() ?? '-';
      }

      return _extendedData?.currentDasha ?? _moonSummary?.currentDasa ?? '-';
    } catch (e) {
      return '-';
    }
  }


  Widget _buildAstrologicalCharts(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final profiles = _safeGetProfiles(_dashboard);

    // Determine active profile (prefer ActiveProfileProvider, else first available)
    final activeProvider =
        Provider.of<ActiveProfileProvider>(context, listen: false);
    final String? activeId = activeProvider.activeProfileId;
    dynamic selectedProfile;

    if (profiles != null && profiles.isNotEmpty) {
      if (activeId != null && activeId.isNotEmpty) {
        try {
          // Handle both typed model and map shapes
          selectedProfile = profiles.firstWhere(
            (p) {
              try {
                final pid = (p is Map)
                    ? (p['id']?.toString() ?? '')
                    : ((p as dynamic).id?.toString() ?? '');
                return pid == activeId;
              } catch (_) {
                return false;
              }
            },
            orElse: () => profiles.first,
          );
        } catch (_) {
          selectedProfile = profiles.first;
        }
      } else {
        selectedProfile = profiles.first;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Astrological Charts',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 18 : 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/rasi-chart');
              },
              child: Text(
                'View All',
                style: TextStyle(
                  color: const Color(0xFFFFA726),
                  fontWeight: FontWeight.w600,
                  fontSize: isVerySmallScreen ? 12 : 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Display ONLY the active profile's charts
        if (selectedProfile != null)
          _buildProfileChartCard(context, selectedProfile)
        else
          _buildNoChartsPlaceholder(),
      ],
    );
  }

  Widget _buildProfileChartCard(BuildContext context, dynamic profile) {
    final profiles = _safeGetProfiles(_dashboard);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // ✅ NEW: Display real astrology data
                    Text(
                      profile.zodiacSign ?? 'Calculating...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      // 'Moon: ${profile.moonSign ?? 'Calculating...'} | Nakshatra: ${profile.nakshatra ?? 'Calculating...'}',
                      [
                        'Moon',
                        (_extendedData?.moonSignName ??
                                _moonSummary?.moonSign ??
                                'checking...')
                            .toString(),
                        (_extendedData?.moonSignNumber != null)
                            ? '(${_extendedData!.moonSignNumber})'
                            : '',
                        // (_moonSummary?.moonSign != null)
                        //     ? ' | ${_moonSummary!.moonSign}'
                        //     : '',
                        // (profiles != null &&
                        //         profiles.isNotEmpty &&
                        //         profiles.first.moonSign != null)
                        //     ? ' | ${profiles.first.moonSign}'
                        //     : '',
                        'Nakshatra',
                        (_extendedData?.nakshatra != null)
                            ? ' | ${_extendedData!.nakshatra}'
                            : '',
                        // (_extendedData?.nakshatraNumber != null)
                        //     ? ' (${_extendedData!.nakshatraNumber})'
                        //     : '',
                      ].join(' '),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                profile.zodiacSign != null
                    ? '♈♉♊♋♌♍♎♏♐♑♒♓'.split('')[DateTime.now().millisecond % 12]
                    : '⭐',
                style: const TextStyle(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ✅ NEW: Display real astrology calculation status
          if (profile.astrologyCalculationMethod != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '✅ Real ${profile.astrologyCalculationMethod} Calculations',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              // child: Text(
              //   '⏳ Calculating Real Astrology...',
              //   style: TextStyle(
              //     fontSize: 10,
              //     color: Colors.orange.shade800,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildChartCard(
                  'Rasi Chart',
                  Icons.pie_chart,
                  const Color(0xFFFFA726),
                  'Birth Chart',
                  '☀️',
                  onViewDetails: () async {
                    await _navigateToChart(context, profile.id, 'rasi');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChartCard(
                  'Navamsa Chart',
                  Icons.show_chart,
                  const Color(0xFFFF8A50),
                  'D9 Chart',
                  '🌙',
                  onViewDetails: () async {
                    await _navigateToChart(context, profile.id, 'navamsa');
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildChartCard(
                  'Dasha Timeline',
                  Icons.schedule,
                  const Color(0xFF6C63FF),
                  'Time Periods',
                  '⏳',
                  onViewDetails: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => DashaTimeline(profile: profile.id,)));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChartCard(
                  'Transit Chart',
                  Icons.sync,
                  const Color(0xFF9F7AEA),
                  'Current Transit',
                  '🔄',
                  onViewDetails: () async {
                    await _navigateToChart(context, profile.id, 'transit');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoChartsPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_awesome,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Charts Available',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a profile to generate astrology charts',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToChart(
      BuildContext context, String profileId, String chartType) async {
    try {
      // Load complete profile data including charts
      final dashboardProvider =
          Provider.of<DashboardProvider>(context, listen: false);
      final enhancedProfile =
          await dashboardProvider.getEnhancedProfile(profileId);

      if (enhancedProfile != null) {
        // Generate chart data if not available
        if (enhancedProfile.astrologyChart == null) {
          final profileProvider =
              Provider.of<ProfileProvider>(context, listen: false);
          await profileProvider.generateProfileChart(profileId);
        }

        // Navigate to chart page with profile data
        Navigator.pushNamed(
          context,
          '/rasi-chart',
          arguments: {
            'profile': enhancedProfile.toJson(),
            'chart_type': chartType,
          },
        );
      }
    } catch (e) {
      print('Error navigating to chart: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading chart: $e')),
      );
    }
  }

  Widget _buildChartCard(
      String title, IconData icon, Color color, String subtitle, String emoji,
      {VoidCallback? onViewDetails}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
              Icon(icon, color: color, size: isVerySmallScreen ? 14 : 16),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: isVerySmallScreen ? 70 : 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    emoji,
                    style: TextStyle(fontSize: isVerySmallScreen ? 20 : 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 10 : 12,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onViewDetails ?? () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: Text(
                'View Details',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 10 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityMeter(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;

    // Get average compatibility from real marriage matches or summary
    final matches = _safeGetMarriageMatches(_dashboard);
    double averageCompatibility = 0.0;
    if (matches != null && matches.isNotEmpty) {
      try {
        final ratios = matches.map((m) => _extractMatchRatio(m)).toList();
        averageCompatibility = ratios.isNotEmpty
            ? ratios.reduce((a, b) => a + b) / ratios.length
            : 0.0;
      } catch (_) {
        averageCompatibility = 0.0;
      }
    } else {
      // Fallback to dashboard summary average if available
      averageCompatibility = _getSummaryAverageCompatibilityRatio(_dashboard);
    }

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Compatibility Meter',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: isVerySmallScreen ? 200 : 250,
                  height: isVerySmallScreen ? 100 : 125,
                  child: CustomPaint(
                    painter: SemiCircularGaugePainter(
                      progress: averageCompatibility,
                      progressColor: const Color(0xFF5AB66F),
                      backgroundColor: Colors.grey.shade200,
                    ),
                  ),
                ),
                Positioned(
                  bottom: isVerySmallScreen ? 20 : 25,
                  child: Column(
                    children: [
                      Text(
                        '${(averageCompatibility * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 28 : 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      Text(
                        'Overall Match',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 12 : 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Text(
                    '0',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isVerySmallScreen ? 10 : 12,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Text(
                    '100',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isVerySmallScreen ? 10 : 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (matches != null && matches.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCompatibilityScore(
                    '${(averageCompatibility * 100).toInt()}%',
                    'Overall',
                    const Color(0xFF5AB66F)),
                _buildCompatibilityScore(
                    _extractOverallMatchLabel(matches.first),
                    'Match',
                    const Color(0xFF3B82F6)),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCompatibilityScore(
                    '85%', 'Emotional', const Color(0xFF5AB66F)),
                _buildCompatibilityScore(
                    '72%', 'Mental', const Color(0xFF3B82F6)),
                _buildCompatibilityScore(
                    '91%', 'Physical', const Color(0xFF8B5CF6)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, String? profileId) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: isVerySmallScreen ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.calendar_today,
                  title: 'Daily Horoscope',
                  subtitle: "Get today's predictions",
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA726), Color(0xFFFF8A50)],
                  ),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => PredictionsView(profile: profileId)));                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.favorite,
                  title: 'Marriage Match',
                  subtitle: 'Find compatibility',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEC4899), Color(0xFFF472B6)],
                  ),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => MarriageMatchingHomeView()));
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.phone,
                  title: 'Consult Expert',
                  subtitle: 'Talk to astrologer',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9F7AEA)],
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/services');
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionCard(
                  context,
                  icon: Icons.auto_awesome,
                  title: 'Personal Horoscope',
                  subtitle: '-',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF34D399)],
                  ),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailedAnalysisView(profile: profileId ?? '',rulingPlanet: _getRulingPlanet(),)));
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _generateDailyPredictions(BuildContext context) async {
    try {
      if (_dashboard != null && _dashboard.profiles.isNotEmpty) {
        final profile = _dashboard.profiles.first;

        if (profile.id == null || profile.id.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Invalid profile data. Please refresh and try again.')),
          );
          return;
        }

        // Generate real AI prediction using new astrology service
        final predictions =
            await AstrologyService.getPredictions(profile.id, 'daily');

        print('Generated ${predictions.length} real AI predictions');

        if (predictions.isNotEmpty) {
          // Persist latest daily predictions for this profile so PredictionsView can render immediately
          try {
            await StorageService.savePredictionsData(
              profile.id,
              predictions.map((p) => p.toJson()).toList(),
            );
          } catch (_) {}

          // Navigate to predictions page with real data
          Navigator.pushNamed(context, '/predictions');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('No predictions available at this time.')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please create a profile first')),
        );
      }
    } catch (e) {
      print('Error generating daily predictions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error generating predictions: ${e.toString()}')),
      );
    }
  }

  Future<void> _navigateToPredictions(BuildContext context) async {
    try {
      if (_dashboard?.profiles.isNotEmpty == true) {
        // Navigate to predictions page with real data
        Navigator.pushNamed(context, '/predictions');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please create a profile first')),
        );
      }
    } catch (e) {
      print('Error navigating to predictions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading predictions: $e')),
      );
    }
  }

  // Helper widgets
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String detail,
    required LinearGradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 0,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: isVerySmallScreen ? 20 : 24,
                ),
                Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: isVerySmallScreen ? 16 : 18,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: isVerySmallScreen ? 10 : 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompatibilityScore(String score, String label, Color color) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Column(
      children: [
        Text(
          score,
          style: TextStyle(
            fontSize: isVerySmallScreen ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: isVerySmallScreen ? 10 : 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildPredictionTab(String label, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFFA726) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? const Color(0xFFFFA726) : Colors.grey.shade300,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey.shade600,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPredictionCard({
    required IconData icon,
    required String title,
    required String date,
    required String content,
    required int rating,
    required String status,
    required Color statusColor,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: statusColor, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    color: index < rating
                        ? const Color(0xFFFFA726)
                        : Colors.grey.shade300,
                    size: 14,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Read More',
                  style: TextStyle(
                    color: Color(0xFFFFA726),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlanetaryStrengthItem(
      String planet, String position, double strength, Color color) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Row(
      children: [
        Container(
          width: isVerySmallScreen ? 28 : 32,
          height: isVerySmallScreen ? 28 : 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              planet[0],
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: isVerySmallScreen ? 12 : 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                planet,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                  fontSize: isVerySmallScreen ? 12 : 14,
                ),
              ),
              Text(
                position,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 10 : 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(strength * 100).toInt()}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: isVerySmallScreen ? 12 : 14,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: isVerySmallScreen ? 50 : 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: strength,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, String? profileId) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFFFA726),
      unselectedItemColor: Colors.grey,
      currentIndex: 0, // Dashboard is selected
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on dashboard
            break;
          case 1:
            if (profileId != null) Navigator.of(context).push(MaterialPageRoute(builder: (context) => PredictionsView(profile: profileId)));
            break;
          case 2:
            if (profileId != null) Navigator.of(context).push(MaterialPageRoute(builder: (context) => WalletView(profile: profileId)));
            break;
          case 3:
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => MarriageMatchingHomeView()));
            break;
          case 4:
            Navigator.pushNamed(context, '/profile');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.star),
          label: 'Predictions',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Wallet',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Marriage',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}

class SemiCircularGaugePainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;

  SemiCircularGaugePainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    // Background arc (semi-circle)
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159, // Start from left (π radians)
      3.14159, // Sweep half circle (π radians)
      false,
      backgroundPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159, // Start from left
      3.14159 * progress, // Sweep based on progress
      false,
      progressPaint,
    );

    // Draw scale marks
    final scalePaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    // Draw 0 and 100 marks
    for (int i = 0; i <= 100; i += 20) {
      final angle = 3.14159 + (3.14159 * (i / 100));
      final startPoint = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      final endPoint = Offset(
        center.dx + (radius - 8) * cos(angle),
        center.dy + (radius - 8) * sin(angle),
      );

      canvas.drawLine(startPoint, endPoint, scalePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
