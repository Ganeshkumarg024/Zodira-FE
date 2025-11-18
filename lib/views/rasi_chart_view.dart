import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/astrology_service.dart';
import '../services/api_service.dart';
import '../utils/navigation_utils.dart';
import '../providers/auth_provider.dart';
import 'profile_view_management.dart';

class RasiChartView extends StatefulWidget {
  final dynamic profile;
  final Map<String, dynamic>? firebaseData; // Add this parameter

  const RasiChartView({super.key, this.profile, this.firebaseData}); // Update constructor

  @override
  State<RasiChartView> createState() => _RasiChartViewState();
}

class _RasiChartViewState extends State<RasiChartView>
    with TickerProviderStateMixin {
  late TabController _chartTabController;
  String _selectedChartStyle = 'Rasi Chart';
  String _selectedIndianStyle = 'South Indian Style';

  // Chart data for demonstration
  late List<dynamic> rasiChartCells;
  late List<dynamic> planetAbbreviations;
  late List<dynamic> quickInsights;
  late List<dynamic> chartActions;

  // Tabbed charts (per-part) state
  final List<Map<String, String>> _chartTabs = const [
    {'key': 'rasi', 'label': 'Rasi'},
    {'key': 'navamsa', 'label': 'Navamsa (D9)'},
    {'key': 'd10', 'label': 'D10'},
  ];
  final Map<String, dynamic> _partsCache = {};
  final Map<String, bool> _loadingPart = {};
  final Map<String, String?> _errorPart = {};

  // Add this getter to access firebase data
  Map<String, dynamic>? get _activeDasha => _firebaseData;
  late Map<String, dynamic>? _firebaseData;
  late Future<Map<int, List<Map<String, dynamic>>>> _rasiDataFuture;

  @override
  void initState() {
    super.initState();
    _chartTabController = TabController(length: _chartTabs.length, vsync: this);
    _ensureChartStateMaps();
    _rasiDataFuture = _fetchRasiData();

    // Initialize Firebase data - use passed data or try to fetch
    _firebaseData = widget.firebaseData;
    /*WidgetsBinding.instance.addPostFrameCallback((_) {
      _uploadSampleChartData();
    });*/

    // If no Firebase data was passed, try to fetch it
    if (_firebaseData == null) {
      _fetchFirebaseData();
    } else {
      debugPrint('✅ [RASI_CHART] Using passed Firebase data');
      _debugFirebaseData();
    }

    _chartTabController.addListener(() {
      if (_chartTabController.indexIsChanging) return;
      final key = _chartTabs[_chartTabController.index]['key']!;
      if (_partsCache[key] == null) {
        _fetchChartPart(key);
      }
    });

    _initializeChartWithProfileData();

    if (widget.profile != null) {
      _initializeRealData();
      final firstKey = _chartTabs[0]['key']!;
      if (firstKey == 'rasi') {
        _fetchRasiChartData().then((newData) {
          if (newData != null) {
            setState(() {
              _partsCache['rasi'] = newData;
            });
          }
        });
      } else {
        _fetchChartPart(firstKey);
      }
    }

  }

  Future<void> _fetchFirebaseData() async {
    try {
      debugPrint('🔄 [RASI_CHART] Fetching Firebase data...');
      final profileId = widget.profile?['id']?.toString();
      if (profileId == null || profileId.isEmpty) {
        debugPrint('❌ [RASI_CHART] No profile ID available');
        return;
      }


      debugPrint('⚠️ [RASI_CHART] Firebase fetch not implemented yet');

      // Uncomment and implement when you have your Firebase service:
      /*
    if (firebaseData != null) {
      setState(() {
        _firebaseData = firebaseData;
      });
      debugPrint('✅ [RASI_CHART] Successfully fetched Firebase data');
      _debugFirebaseData();
    } else {
      debugPrint('❌ [RASI_CHART] Failed to fetch Firebase data');
    }
    */

    } catch (e) {
      debugPrint('❌ [RASI_CHART] Error fetching Firebase data: $e');
    }
  }


  void _debugFirebaseData() {
    if (_activeDasha == null) {
      debugPrint('❌ [DEBUG] _activeDasha is null');
      return;
    }

    debugPrint('🔍 [DEBUG] _activeDasha keys: ${_activeDasha!.keys}');

    if (_activeDasha!['allPlanets'] != null) {
      final allPlanets = _activeDasha!['allPlanets'] as Map<String, dynamic>;
      debugPrint('🔍 [DEBUG] allPlanets has ${allPlanets.length} entries');

      allPlanets.forEach((planetKey, planetData) {
        if (planetData is Map) {
          debugPrint('🪐 [DEBUG] $planetKey: house=${planetData['house_number']}, sign=${planetData['zodiac_sign_name']}');
        }
      });
    } else {
      debugPrint('❌ [DEBUG] allPlanets is null');
    }
  }

  Future<void> _initializeRealData() async {
    try {
      // Load real chart data from backend
      final profileId = widget.profile?['id']?.toString();
      if (profileId == null || profileId.isEmpty) {
        print('Profile ID is null or empty, using profile data fallback');
        _initializeChartWithProfileData();
        return;
      }

      final chartData =
          await AstrologyService.generateAstrologyChart(profileId);

      if (chartData != null && chartData.isNotEmpty) {
        setState(() {
          _initializeChartWithRealData(chartData);
        });
      } else {
        print('Chart data is null or empty, using profile data fallback');
        setState(() {
          _initializeChartWithProfileData();
        });
      }
    } catch (e) {
      print('Error loading real chart data: $e');
      // Fallback to profile data if chart generation fails
      _initializeChartWithProfileData();
    }
  }

  void _initializeChartWithRealData(Map<String, dynamic> chartData) {
    // Initialize with real data from backend
    final planetaryPositions = chartData['planetary_positions'] ?? {};
    final houses = chartData['houses'] ?? {};

    // Create chart cells based on real data
    rasiChartCells = List.generate(12, (index) {
      final houseNumber = index + 1;
      final planetsInHouse = planetaryPositions[houseNumber.toString()];

      return {
        'number': houseNumber,
        'planet': planetsInHouse != null ? planetsInHouse.toString() : null,
        'isActive': houseNumber == 1, // Ascendant house
        'hasStar': false,
        'hasMoon': planetsInHouse != null &&
            planetsInHouse.toString().contains('Moon'),
      };
    });

    // Initialize planet abbreviations
    planetAbbreviations = [
      {'abbreviation': 'Su', 'fullName': 'Sun', 'color': Colors.orange},
      {'abbreviation': 'Mo', 'fullName': 'Moon', 'color': Colors.blue},
      {'abbreviation': 'Ma', 'fullName': 'Mars', 'color': Colors.red},
      {'abbreviation': 'Me', 'fullName': 'Mercury', 'color': Colors.green},
      {'abbreviation': 'Ju', 'fullName': 'Jupiter', 'color': Colors.purple},
      {'abbreviation': 'Ve', 'fullName': 'Venus', 'color': Colors.pink},
      {'abbreviation': 'Sa', 'fullName': 'Saturn', 'color': Colors.grey},
      {'abbreviation': 'Ra', 'fullName': 'Rahu', 'color': Colors.black},
      {'abbreviation': 'Ke', 'fullName': 'Ketu', 'color': Colors.brown},
    ];

    // Initialize chart actions
    chartActions = [
      {
        'title': 'Share Chart',
        'subtitle': 'Export as image',
        'icon': Icons.share,
        'color': Colors.yellow.shade600
      },
      {
        'title': 'Save Chart',
        'subtitle': 'Download PDF',
        'icon': Icons.download,
        'color': Colors.orange.shade600
      },
      {
        'title': 'Detailed Report',
        'subtitle': 'Full analysis',
        'icon': Icons.description,
        'color': Colors.purple.shade600
      },
      {
        'title': 'Transit Chart',
        'subtitle': 'Current transits',
        'icon': Icons.timeline,
        'color': Colors.blue.shade600
      },
    ];

    // Initialize insights with real data (with null checks)
    quickInsights = [
      {
        'title': 'Ascendant Sign',
        'value': widget.profile?['zodiac_sign']?.toString() ?? 'Calculating...'
      },
      {
        'title': 'Moon Sign',
        'value': widget.profile?['moon_sign']?.toString() ?? 'Calculating...'
      },
      {
        'title': 'Nakshatra',
        'value': widget.profile?['nakshatra']?.toString() ?? 'Calculating...'
      },
      {
        'title': 'Calculation Method',
        'value': widget.profile?['astrology_calculation_method']?.toString() ??
            'Real API'
      },
    ];
  }

  void _initializeChartWithProfileData() {
    // Initialize with profile data as fallback
    rasiChartCells = [
      {
        'number': 1,
        'planet': 'Su, Me',
        'isActive': true,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 2,
        'planet': 'Mo',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 3,
        'planet': 'Ma',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 4,
        'planet': 'Ra',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 5,
        'planet': 'Ju',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 6,
        'planet': 'Sa',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 7,
        'planet': 'Me',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 8,
        'planet': 'Ke',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 9,
        'planet': 'Ve',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 10,
        'planet': null,
        'isActive': false,
        'hasStar': true,
        'hasMoon': false
      },
      {
        'number': 11,
        'planet': null,
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 12,
        'planet': null,
        'isActive': false,
        'hasStar': false,
        'hasMoon': true
      },
    ];

    // Initialize planet abbreviations
    planetAbbreviations = [
      {'abbreviation': 'Su', 'fullName': 'Sun', 'color': Colors.orange},
      {'abbreviation': 'Mo', 'fullName': 'Moon', 'color': Colors.blue},
      {'abbreviation': 'Ma', 'fullName': 'Mars', 'color': Colors.red},
      {'abbreviation': 'Me', 'fullName': 'Mercury', 'color': Colors.green},
      {'abbreviation': 'Ju', 'fullName': 'Jupiter', 'color': Colors.purple},
      {'abbreviation': 'Ve', 'fullName': 'Venus', 'color': Colors.pink},
      {'abbreviation': 'Sa', 'fullName': 'Saturn', 'color': Colors.grey},
      {'abbreviation': 'Ra', 'fullName': 'Rahu', 'color': Colors.black},
      {'abbreviation': 'Ke', 'fullName': 'Ketu', 'color': Colors.brown},
    ];

    // Initialize chart actions
    chartActions = [
      {
        'title': 'Share Chart',
        'subtitle': 'Export as image',
        'icon': Icons.share,
        'color': Colors.yellow.shade600
      },
      {
        'title': 'Save Chart',
        'subtitle': 'Download PDF',
        'icon': Icons.download,
        'color': Colors.orange.shade600
      },
      {
        'title': 'Detailed Report',
        'subtitle': 'Full analysis',
        'icon': Icons.description,
        'color': Colors.purple.shade600
      },
      {
        'title': 'Transit Chart',
        'subtitle': 'Current transits',
        'icon': Icons.timeline,
        'color': Colors.blue.shade600
      },
    ];

    // Initialize insights with profile data (with null checks)
    quickInsights = [
      {
        'title': 'Ascendant Sign',
        'value': widget.profile?['zodiac_sign']?.toString() ?? 'Leo'
      },
      {
        'title': 'Moon Sign',
        'value': widget.profile?['moon_sign']?.toString() ?? 'Cancer'
      },
      {
        'title': 'Nakshatra',
        'value': widget.profile?['nakshatra']?.toString() ?? 'Magha'
      },
      {'title': 'Calculation Method', 'value': 'Real API'},
    ];
  }

  @override
  void dispose() {
    _chartTabController.dispose();
    super.dispose();
  }

  // Ensure per-part maps have entries for all tabs
  void _ensureChartStateMaps() {
    for (final t in _chartTabs) {
      final key = t['key']!;
      _loadingPart.putIfAbsent(key, () => false);
      _errorPart.putIfAbsent(key, () => null);
      _partsCache.putIfAbsent(key, () => null);
    }
  }

  // Fetch a specific chart part by type and cache results
  Future<void> _fetchChartPart(String chartType) async {
    final profileId = widget.profile?['id']?.toString();
    if (profileId == null || profileId.isEmpty) return;
    if (_loadingPart[chartType] == true) return;

    setState(() {
      _loadingPart[chartType] = true;
      _errorPart[chartType] = null;
    });

    try {
      // Build strict payload to avoid DateTime serialization issues
      final payload =
          AstrologyService.buildChartRequestPayloadFromProfile(widget.profile);

      // Fire generation request first (best-effort)
      if (payload != null) {
        try {
          await ApiService.generateAstrologyChartPart(
              profileId, chartType, payload);
        } catch (_) {
          // ignore generation errors; we'll still attempt to fetch
        }
      }

      // Poll GET a few times with small backoff to allow async generation
      dynamic data;
      String? lastError;
      for (int attempt = 0; attempt < 3; attempt++) {
        final resp =
            await ApiService.getAstrologyChartPart(profileId, chartType);
        if (resp.success && resp.data != null) {
          data = resp.data;
          // Print raw response for inspection
          try {
            debugPrint(
                'Astrology ChartPart [$chartType] raw: ${jsonEncode(resp.data)}');
          } catch (_) {}
          break;
        } else {
          lastError = resp.error;
          await Future.delayed(const Duration(milliseconds: 600));
        }
      }

      if (data != null) {
        setState(() {
          _partsCache[chartType] = data;
          _loadingPart[chartType] = false;
        });
        return;
      }

      // Fallback: combined overview
      final fallback = await ApiService.getAstrologyChartsCombined(profileId);
      if (fallback.success && fallback.data != null) {
        setState(() {
          _partsCache[chartType] = {'combined': fallback.data};
          _loadingPart[chartType] = false;
          _errorPart[chartType] =
              lastError ?? 'This part is not available, showing overview.';
        });
      } else {
        setState(() {
          _loadingPart[chartType] = false;
          _errorPart[chartType] =
              lastError ?? 'Failed to load chart part ($chartType)';
        });
      }
    } catch (e) {
      setState(() {
        _loadingPart[chartType] = false;
        _errorPart[chartType] = e.toString();
      });
    }
  }

  // Build per-part view with loading, error, and data states
// Update the _buildChartPartView method
  Widget _buildChartPartView(String chartType, bool isVerySmallScreen) {
    final isLoading = _loadingPart[chartType] ?? false;
    final error = _errorPart[chartType];
    final data = _partsCache[chartType];

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error,
              style: TextStyle(color: AppTheme.errorColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _fetchChartPart(chartType),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    // For Rasi chart, use Firebase data if available
    if (chartType == 'rasi') {
      if (data != null && data is Map && data.containsKey('output')) {
        final rasiData = Map<String, dynamic>.from(data);
        return _buildRasiChartFromFirebase(rasiData, isVerySmallScreen);
      } else {
        return FutureBuilder<Map<String, dynamic>?>(
          future: _fetchRasiChartData(), // will get data from Firebase
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No Rasi chart data available.'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        _fetchRasiChartData().then((newData) {
                          if (newData != null) {
                            setState(() {
                              _partsCache['rasi'] = newData;
                            });
                          }
                        });
                      },
                      child: const Text('Retry Fetch Rasi'),
                    ),
                  ],
                ),
              );
            } else {
              final chartData = Map<String, dynamic>.from(snapshot.data!);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _partsCache['rasi'] = chartData;
                });
              });
              return _buildRasiChartFromFirebase(chartData, isVerySmallScreen);
            }
          },
        );
      }
    }

    // For Navamsa and D10, try to fetch from Firebase first
    if (chartType == 'navamsa' || chartType == 'd10') {
      if (data != null && data is Map && data.containsKey('output')) {
        // Use cached Firebase data
        if (chartType == 'navamsa') {
          return _buildNavamsaChartFromFirebase(data, isVerySmallScreen);
        } else {
          return _buildD10ChartFromFirebase(data, isVerySmallScreen);
        }
      } else {
        // Try to fetch from Firebase
        return FutureBuilder<Map<String, dynamic>?>(
          future: chartType == 'navamsa' ? _fetchNavamsaData() : _fetchD10Data(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('No $chartType data available in Firebase'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (chartType == 'navamsa') {
                          _fetchNavamsaData().then((newData) {
                            if (newData != null) {
                              setState(() {
                                _partsCache['navamsa'] = newData;
                              });
                            }
                          });
                        } else {
                          _fetchD10Data().then((newData) {
                            if (newData != null) {
                              setState(() {
                                _partsCache['d10'] = newData;
                              });
                            }
                          });
                        }
                      },
                      child: Text('Retry Fetch $chartType'),
                    ),
                  ],
                ),
              );
            } else {
              // Cache the data and build chart
              final chartData = snapshot.data!;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _partsCache[chartType] = chartData;
                });
              });

              if (chartType == 'navamsa') {
                return _buildNavamsaChartFromFirebase(chartData, isVerySmallScreen);
              } else {
                return _buildD10ChartFromFirebase(chartData, isVerySmallScreen);
              }
            }
          },
        );
      }
    }

    if (data == null || (data is Map && data.isEmpty)) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No data available for this chart part.'),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _fetchChartPart(chartType),
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return _renderDataWidget(data, isVerySmallScreen);
  }

  Future<Map<String, dynamic>?> _fetchRasiChartData() async {
    try {
      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      if (userId == null || userId.isEmpty) {
        debugPrint('❌ [D10] No user ID available');
        return null;
      }

      final profileId = widget.profile?['id']?.toString();
      final docId = '${userId}_${profileId}';
      final doc = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(docId)
          .get();

      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null || !data.containsKey('planets_extended')) return null;
      return Map<String, dynamic>.from(data['planets_extended']);
    } catch (e) {
      debugPrint('Error fetching Rasi chart data: $e');
      return null;
    }
  }

// Add D10 fetch method
  Future<Map<String, dynamic>?> _fetchD10Data() async {
    try {
      final profileId = widget.profile?['id']?.toString();
      if (profileId == null || profileId.isEmpty) {
        debugPrint('❌ [D10] No profile ID available');
        return null;
      }

      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      if (userId == null || userId.isEmpty) {
        debugPrint('❌ [D10] No user ID available');
        return null;
      }

      final docId = '${userId}_${profileId}';
      //Now what i add like need fix
      final doc = await FirebaseFirestore.instance
          .collection('astrology_chart_parts')
          .doc(docId)
          .get();

      if (!doc.exists) {
        debugPrint('❌ [D10] No D10 data found for docId $docId');
        return null;
      }

      final data = doc.data();
      if (data?['d10'] != null) {
        debugPrint('✅ [D10] Successfully fetched D10 data');
        return data!['d10'] as Map<String, dynamic>;
      } else {
        debugPrint('❌ [D10] D10 data not found in document');
        return null;
      }
    } catch (e) {
      debugPrint('❌ [D10] Error fetching D10 data: $e');
      return null;
    }
  }

  Widget _buildRasiChartFromFirebase(Map<String, dynamic> data, bool isVerySmallScreen) {
    final planets = data['output'] ?? {};
    return _buildDynamicSouthIndianRasiChart(planets, isVerySmallScreen);
  }



  Future<void> _uploadSampleChartData() async {
    try {
      final profileId = widget.profile?['id']?.toString();
      if (profileId == null) return;

      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      if (userId == null || userId.isEmpty) return;

      final docId = '${userId}_${profileId}';

      final sampleData = {
        'navamsa': {
          'output': {
            '0': {
              'current_sign': 3,
              'house_number': 1,
              'isRetro': "false",
              'name': "Ascendant"
            },
            '1': {
              'current_sign': 12,
              'house_number': 10,
              'isRetro': "false",
              'name': "Sun"
            },
            '2': {
              'current_sign': 11,
              'house_number': 9,
              'isRetro': "false",
              'name': "Moon"
            },
            '3': {
              'current_sign': 5,
              'house_number': 3,
              'isRetro': "false",
              'name': "Mars"
            },
            '4': {
              'current_sign': 3,
              'house_number': 1,
              'isRetro': "false",
              'name': "Mercury"
            },
            '5': {
              'current_sign': 10,
              'house_number': 8,
              'isRetro': "false",
              'name': "Jupiter"
            },
            '6': {
              'current_sign': 11,
              'house_number': 9,
              'isRetro': "false",
              'name': "Venus"
            },
            '7': {
              'current_sign': 11,
              'house_number': 9,
              'isRetro': "false",
              'name': "Saturn"
            },
            '8': {
              'current_sign': 5,
              'house_number': 3,
              'isRetro': "true",
              'name': "Rahu"
            },
            '9': {
              'current_sign': 11,
              'house_number': 9,
              'isRetro': "true",
              'name': "Ketu"
            },
            'statusCode': 200
          }
        },
        'd10': {
          'output': {
            '0': {
              'current_sign': 8,
              'house_number': 1,
              'isRetro': "false",
              'name': "Ascendant"
            },
            '1': {
              'current_sign': 5,
              'house_number': 10,
              'isRetro': "false",
              'name': "Sun"
            },
            '2': {
              'current_sign': 12,
              'house_number': 5,
              'isRetro': "false",
              'name': "Moon"
            },
            '3': {
              'current_sign': 9,
              'house_number': 2,
              'isRetro': "false",
              'name': "Mars"
            },
            '4': {
              'current_sign': 8,
              'house_number': 1,
              'isRetro': "false",
              'name': "Mercury"
            },
            '5': {
              'current_sign': 3,
              'house_number': 8,
              'isRetro': "false",
              'name': "Jupiter"
            },
            '6': {
              'current_sign': 7,
              'house_number': 12,
              'isRetro': "false",
              'name': "Venus"
            },
            '7': {
              'current_sign': 4,
              'house_number': 9,
              'isRetro': "false",
              'name': "Saturn"
            },
            '8': {
              'current_sign': 10,
              'house_number': 3,
              'isRetro': "true",
              'name': "Rahu"
            },
            '9': {
              'current_sign': 4,
              'house_number': 9,
              'isRetro': "true",
              'name': "Ketu"
            },
            'statusCode': 200
          }
        },
        'profile_id': profileId,
        'updated_at': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('astrology_chart_parts')
          .doc(docId)
          .set(sampleData, SetOptions(merge: true));

      debugPrint('✅ Sample chart data uploaded successfully for docId $docId');
    } catch (e) {
      debugPrint('❌ Error uploading sample chart data: $e');
    }
  }


  Widget _buildChartFromApiData(dynamic data, bool isVerySmallScreen) {
    // Your existing API data rendering logic here
    return _renderDataWidget(data, isVerySmallScreen);
  }
  Widget _buildDynamicSouthIndianRasiChart(Map<String, dynamic> allPlanets, bool isVerySmallScreen) {
    // Create house assignments based on actual Firebase data
    final Map<int, List<Map<String, dynamic>>> houseAssignments = {};
    for (int i = 1; i <= 12; i++) {
      houseAssignments[i] = [];
    }

    // Assign planets to houses based on their actual house_number from Firebase
    allPlanets.forEach((planetKey, planetData) {
      if (planetData is Map) {
        final houseStr = planetData['house_number']?.toString() ?? '';
        final houseNum = int.tryParse(houseStr);
        if (houseNum != null && houseNum >= 1 && houseNum <= 12) {
          houseAssignments[houseNum]!.add({
            'name': planetData['localized_name'] ?? planetKey,
            'abbreviation': _getPlanetAbbreviation(planetKey),
            'zodiac_sign_name': planetData['zodiac_sign_name'] ?? '',
            'current_sign': planetData['current_sign'] ?? '',
            'isRetro': planetData['isRetro'] ?? false,
          });
        } else {
          debugPrint('⚠️ Planet $planetKey has invalid house number: $houseStr');
        }
      }
    });

    // Debug: Print house assignments
    houseAssignments.forEach((house, planets) {
      if (planets.isNotEmpty) {
        debugPrint('🏠 House $house: ${planets.map((p) => p['name']).toList()}');
      }
    });

    // South Indian fixed layout - 4x4 grid with empty center
    final gridPositions = [
      // Row 1: Houses 12, 1, 2, 3
      {'house': 12, 'row': 0, 'col': 0},
      {'house': 1, 'row': 0, 'col': 1},
      {'house': 2, 'row': 0, 'col': 2},
      {'house': 3, 'row': 0, 'col': 3},

      // Row 2: House 11, empty, empty, House 4
      {'house': 11, 'row': 1, 'col': 0},
      null, // Empty
      null, // Empty
      {'house': 4, 'row': 1, 'col': 3},

      // Row 3: House 10, empty, empty, House 5
      {'house': 10, 'row': 2, 'col': 0},
      null, // Empty
      null, // Empty
      {'house': 5, 'row': 2, 'col': 3},

      // Row 4: Houses 9, 8, 7, 6
      {'house': 9, 'row': 3, 'col': 0},
      {'house': 8, 'row': 3, 'col': 1},
      {'house': 7, 'row': 3, 'col': 2},
      {'house': 6, 'row': 3, 'col': 3},
    ];

    return Stack(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 1,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: 16,
          itemBuilder: (context, index) {
            if (index >= gridPositions.length) return const SizedBox.shrink();

            final position = gridPositions[index];
            if (position == null) {
              // Empty center cells
              return const SizedBox.shrink();
            }

            final houseNumber = position['house'] as int;
            final planetsInHouse = houseAssignments[houseNumber] ?? [];

            return _buildDynamicHouseTile(
              houseNumber,
              planetsInHouse,
              isVerySmallScreen,
            );
          },
        ),

        // Center overlay with chart name
        /*Center(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmallScreen ? 12 : 16,
              vertical: isVerySmallScreen ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primaryColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              'Rasi Chart',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ),*/
      ],
    );
  }

  Widget _buildDynamicHouseTile(
      int houseNumber,
      List<Map<String, dynamic>> planets,
      bool isVerySmallScreen,
      ) {
    // Get zodiac sign for this house based on planets in it
    String zodiacSignName = '';
    if (planets.isNotEmpty) {
      // Use the first planet's zodiac sign name for this house
      zodiacSignName = planets.first['zodiac_sign_name']?.toString() ?? '';
    }

    // Get planet abbreviations
    final planetAbbreviations = planets
        .map((p) => p['abbreviation']?.toString() ?? '')
        .where((abbr) => abbr.isNotEmpty)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.secondaryColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Zodiac Sign Name (from Firebase)
          /*Text(
            zodiacSignName.isNotEmpty ? zodiacSignName : 'House $houseNumber',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 9 : 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),*/

          // Planets in this house
          if (planetAbbreviations.isNotEmpty)
            Text(
              planetAbbreviations.join(', '),
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          else
            Text(
              '-',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade400,
              ),
            ),

          // House number
          /*Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'H$houseNumber',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 8 : 9,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),*/
        ],
      ),
    );
  }

  // Add planet abbreviation helper
  String _getPlanetAbbreviation(String planetName) {
    final name = planetName.toLowerCase();
    switch (name) {
      case 'sun': return 'Su';
      case 'moon': return 'Mo';
      case 'mars': return 'Ma';
      case 'mercury': return 'Me';
      case 'jupiter': return 'Ju';
      case 'venus': return 'Ve';
      case 'saturn': return 'Sa';
      case 'rahu': return 'Ra';
      case 'ketu': return 'Ke';
      case 'ascendant': return 'As';
      default:
      // Fallback: use first two letters of the name
        return planetName.length >= 2 ? planetName.substring(0, 2) : planetName;
    }
  }

  // Generic renderer for unknown provider-shaped maps
  Widget _renderDataWidget(Map<String, dynamic> data, bool isVerySmallScreen) {
    // Prefer inner 'data' key if present
    final top = (data['data'] is Map<String, dynamic>)
        ? data['data'] as Map<String, dynamic>
        : data;

    final tiles = <Widget>[];
    top.forEach((key, value) {
      Widget content;
      if (value is Map) {
        final kv = (value as Map)
            .entries
            .map((e) => '${e.key}: ${e.value}')
            .join('\n');
        content = Text(kv,
            style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade700));
      } else if (value is List) {
        final lines = value
            .map((e) => e is Map
                ? (e.entries.map((x) => '${x.key}: ${x.value}').join(', '))
                : e.toString())
            .join('\n');
        content = Text(lines,
            style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade700));
      } else {
        content = Text(value?.toString() ?? '',
            style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade700));
      }

      tiles.add(
        Container(
          margin: EdgeInsets.only(bottom: isVerySmallScreen ? 8 : 12),
          padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: isVerySmallScreen ? 6 : 8,
                offset: const Offset(0, 3),
              ),
            ],
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                key.toString().toUpperCase(),
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 6),
              content,
            ],
          ),
        ),
      );
    });

    if (tiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Empty chart data'),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                final idx = _chartTabController.index;
                final key = _chartTabs[idx]['key']!;
                _fetchChartPart(key);
              },
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return Column(children: tiles);
  }

  void _initializeMockData() {
    // 3x3 grid for Rasi Chart (9 cells, but we'll show 12 numbers)
    rasiChartCells = [
      {
        'number': 1,
        'planet': 'Su, Me',
        'isActive': true,
        'hasStar': false,
        'hasMoon': false
      }, // Active cell (Ascendant)
      {
        'number': 2,
        'planet': 'Mo',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 3,
        'planet': 'Ma',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 4,
        'planet': 'Ra',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 5,
        'planet': 'Ju',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 6,
        'planet': 'Sa',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 7,
        'planet': 'Me',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 8,
        'planet': 'Ke',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 9,
        'planet': 'Ve',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 10,
        'planet': null,
        'isActive': false,
        'hasStar': true,
        'hasMoon': false
      }, // Special cell with star
      {
        'number': 11,
        'planet': null,
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
      },
      {
        'number': 12,
        'planet': null,
        'isActive': false,
        'hasStar': false,
        'hasMoon': true
      }, // Special cell with moon
    ];

    planetAbbreviations = [
      {'abbreviation': 'Su', 'fullName': 'Sun', 'color': Colors.orange},
      {'abbreviation': 'Mo', 'fullName': 'Moon', 'color': Colors.blue},
      {'abbreviation': 'Ma', 'fullName': 'Mars', 'color': Colors.red},
      {'abbreviation': 'Me', 'fullName': 'Mercury', 'color': Colors.green},
      {'abbreviation': 'Ju', 'fullName': 'Jupiter', 'color': Colors.purple},
      {'abbreviation': 'Ve', 'fullName': 'Venus', 'color': Colors.pink},
      {'abbreviation': 'Sa', 'fullName': 'Saturn', 'color': Colors.grey},
      {'abbreviation': 'Ra', 'fullName': 'Rahu', 'color': Colors.black},
      {'abbreviation': 'Ke', 'fullName': 'Ketu', 'color': Colors.brown},
    ];

    quickInsights = [
      {'title': 'Ascendant Sign', 'value': 'Leo'},
      {'title': 'Moon Sign', 'value': 'Cancer'},
      {'title': 'Strongest Planet', 'value': 'Jupiter'},
      {'title': 'Current Dasha', 'value': 'Venus Mahadasha'},
    ];

    chartActions = [
      {
        'title': 'Share Chart',
        'subtitle': 'Export as image',
        'icon': Icons.share,
        'color': Colors.yellow
      },
      {
        'title': 'Save Chart',
        'subtitle': 'Download PDF',
        'icon': Icons.download,
        'color': Colors.orange
      },
      {
        'title': 'Detailed Report',
        'subtitle': 'Full analysis',
        'icon': Icons.description,
        'color': Colors.purple
      },
      {
        'title': 'Transit Chart',
        'subtitle': 'Current transits',
        'icon': Icons.timeline,
        'color': Colors.blue
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final isSmallScreen = screenWidth < 600;

    return WillPopScope(
      onWillPop: () async {
        // Navigate back to dashboard instead of showing blank page
        Navigator.of(context).pushReplacementNamed('/dashboard');
        return false; // Don't pop the current route
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10,),
              _buildProfileHeaderCard(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 12 : 16),
              _buildRasiChartSection(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildPlanetAbbreviations(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildQuickInsights(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildChartActions(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 20 : 32),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 10),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Consistent back navigation control
              IconButton(
                constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                padding: EdgeInsets.zero,
                tooltip: 'Back',
                onPressed: () => NavigationUtils.goBackOrDashboard(context),
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              Text(
                'Rasi Chart',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ProfileManagementView()),
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white24,
                      backgroundImage:
                          (widget.profile?['profilePicUrl']?.toString() ?? '')
                                  .isNotEmpty
                              ? NetworkImage(widget.profile!['profilePicUrl'])
                              : null,
                      child: (widget.profile?['profilePicUrl'] == null ||
                              (widget.profile?['profilePicUrl']
                                      ?.toString()
                                      .isEmpty ??
                                  true))
                          ? Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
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

  Widget _buildProfileHeaderCard(bool isVerySmallScreen, bool isSmallScreen) {
    final name = widget.profile?['name']?.toString() ?? 'Your Profile';
    final sign = widget.profile?['zodiac_sign']?.toString() ?? '';
    final dob = widget.profile?['dob']?.toString() ?? '';
    final city = (widget.profile?['birth_place'] ??
            widget.profile?['pob'] ??
            widget.profile?['birthPlace'])
        ?.toString();
    final tob = widget.profile?['tob']?.toString() ?? '';
    final avatarUrl = widget.profile?['profilePicUrl']?.toString() ?? '';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: isVerySmallScreen ? 22 : 24,
              backgroundColor: AppTheme.primaryColor.withOpacity(0.3),
              backgroundImage:
                  avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
              child: avatarUrl.isEmpty
                  ? Icon(
                      Icons.person,
                      color: AppTheme.secondaryColor,
                      size: isVerySmallScreen ? 20 : 22,
                    )
                  : null,
            ),
            SizedBox(width: isVerySmallScreen ? 12 : 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isVerySmallScreen
                          ? 14
                          : isSmallScreen
                              ? 16
                              : 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    [
                      if (sign.isNotEmpty) sign,
                      if (dob.isNotEmpty) 'Born: $dob',
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 10 : 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if ((city?.isNotEmpty ?? false) || tob.isNotEmpty) ...[
                    SizedBox(height: 2),
                    Text(
                      [
                        if (city != null && city!.isNotEmpty) city!,
                        if (tob.isNotEmpty) tob,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 8 : 12),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileManagementView(),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  'Switch',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: isVerySmallScreen ? 12 : 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<int, List<Map<String, dynamic>>>> _fetchRasiData() async {
    try {
      // Access the document directly - no subcollection needed

      // final doc = await FirebaseFirestore.instance
      //     .collection('astrology_dashboard_extras')
      //     .doc(profileId)
      //     .get(); // Direct document access
       final profileId = "${widget.profile['id']}"; // Use your actual profile ID
       final userId = Provider.of<AuthProvider>(context, listen: false).userId;
            if (userId == null || userId.isEmpty) {
              debugPrint('❌ [D10] No user ID available');
              return {};
            }

      final docId = '${userId}_${profileId}';
      final docSnapshot = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(docId)
          .get();

      if (!docSnapshot.exists) throw Exception('Profile not found for $docId');

      final data = docSnapshot.data()!;
      final planets = data['planets_extended']['output'] ?? {};
      print("planets---${widget.profile['id']}");
      print("planets---$planets");
      // Group planets by their current_sign (1-12)
      final Map<int, List<Map<String, dynamic>>> grouped = {};

      // Process each planet in planets_extended
      for (final planetEntry in planets.entries) {
        final planet = planetEntry.value as Map<String, dynamic>;
        final int sign = planet['current_sign'] ?? 0;
        if (sign >= 1 && sign <= 12) {
          grouped.putIfAbsent(sign, () => []);
          grouped[sign]!.add(planet);
        }
      }

      // Also add Ascendant if it exists
      if (data.containsKey('Ascendant')) {
        final ascendant = data['Ascendant'] as Map<String, dynamic>;
        final int sign = ascendant['current_sign'] ?? 0;
        if (sign >= 1 && sign <= 12) {
          grouped.putIfAbsent(sign, () => []);
          grouped[sign]!.add(ascendant);
        }
      }

      return grouped;
    } catch (e) {
      debugPrint('Error fetching Firestore data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> _fetchNavamsaData() async {
    try {
      final profileId = widget.profile?['id']?.toString();
      if (profileId == null || profileId.isEmpty) {
        debugPrint('❌ [NAVAMSA] No profile ID available');
        return null;
      }

      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      if (userId == null || userId.isEmpty) {
        debugPrint('❌ [NAVAMSA] No user ID available');
        return null;
      }

      final docId = '${userId}_${profileId}';
      final doc = await FirebaseFirestore.instance
          .collection('astrology_chart_parts')
          .doc(docId)
          .get();

      if (!doc.exists) {
        debugPrint('❌ [NAVAMSA] No Navamsa data found for docId $docId');
        return null;
      }

      final data = doc.data();
      if (data?['navamsa'] != null) {
        debugPrint('✅ [NAVAMSA] Successfully fetched Navamsa data');
        return data!['navamsa'] as Map<String, dynamic>;
      } else {
        debugPrint('❌ [NAVAMSA] Navamsa data not found in document');
        return null;
      }
    } catch (e) {
      debugPrint('❌ [NAVAMSA] Error fetching Navamsa data: $e');
      return null;
    }
  }

  Widget _buildNavamsaChartFromFirebase(Map<dynamic, dynamic> navamsaData, bool isVerySmallScreen) {
    final output = navamsaData['output'] as Map<String, dynamic>?;
    if (output == null) {
      return const Center(child: Text('No Navamsa data available'));
    }

    // Group planets by house number
    final Map<int, List<Map<String, dynamic>>> houseAssignments = {};
    for (int i = 1; i <= 12; i++) {
      houseAssignments[i] = [];
    }

    // Process each planet in Navamsa output
    output.forEach((key, planetData) {
      if (planetData is Map && planetData['house_number'] != null) {
        final houseNum = int.tryParse(planetData['house_number'].toString());
        if (houseNum != null && houseNum >= 1 && houseNum <= 12) {
          houseAssignments[houseNum]!.add({
            'name': planetData['name'] ?? 'Unknown',
            'abbreviation': _getPlanetAbbreviation(planetData['name']?.toString() ?? ''),
            'current_sign': planetData['current_sign'] ?? 0,
            'isRetro': planetData['isRetro'] ?? false,
          });
        }
      }
    });

    // Debug: Print house assignments
    houseAssignments.forEach((house, planets) {
      if (planets.isNotEmpty) {
        debugPrint('🏠 Navamsa House $house: ${planets.map((p) => p['name']).toList()}');
      }
    });

    return _buildSouthIndianStyleChart(
      houseAssignments,
      'Navamsa Chart (D9)',
      isVerySmallScreen,
    );
  }

// Build D10 chart from Firebase data
  Widget _buildD10ChartFromFirebase(Map<dynamic, dynamic> d10Data, bool isVerySmallScreen) {
    final output = d10Data['output'] as Map<String, dynamic>?;
    if (output == null) {
      return const Center(child: Text('No D10 data available'));
    }

    // Group planets by house number
    final Map<int, List<Map<String, dynamic>>> houseAssignments = {};
    for (int i = 1; i <= 12; i++) {
      houseAssignments[i] = [];
    }

    // Process each planet in D10 output
    output.forEach((key, planetData) {
      if (planetData is Map && planetData['house_number'] != null) {
        final houseNum = int.tryParse(planetData['house_number'].toString());
        if (houseNum != null && houseNum >= 1 && houseNum <= 12) {
          houseAssignments[houseNum]!.add({
            'name': planetData['name'] ?? 'Unknown',
            'abbreviation': _getPlanetAbbreviation(planetData['name']?.toString() ?? ''),
            'current_sign': planetData['current_sign'] ?? 0,
            'isRetro': planetData['isRetro'] ?? false,
          });
        }
      }
    });

    return _buildSouthIndianStyleChart(
      houseAssignments,
      'D10 Chart',
      isVerySmallScreen,
    );
  }

  Widget _buildSouthIndianStyleChart(
      Map<int, List<Map<String, dynamic>>> houseAssignments,
      String chartTitle,
      bool isVerySmallScreen,
      ) {
    // South Indian fixed layout - 4x4 grid with empty center
    final gridPositions = [
      // Row 1: Houses 12, 1, 2, 3
      {'house': 12, 'row': 0, 'col': 0},
      {'house': 1, 'row': 0, 'col': 1},
      {'house': 2, 'row': 0, 'col': 2},
      {'house': 3, 'row': 0, 'col': 3},

      // Row 2: House 11, empty, empty, House 4
      {'house': 11, 'row': 1, 'col': 0},
      null, // Empty
      null, // Empty
      {'house': 4, 'row': 1, 'col': 3},

      // Row 3: House 10, empty, empty, House 5
      {'house': 10, 'row': 2, 'col': 0},
      null, // Empty
      null, // Empty
      {'house': 5, 'row': 2, 'col': 3},

      // Row 4: Houses 9, 8, 7, 6
      {'house': 9, 'row': 3, 'col': 0},
      {'house': 8, 'row': 3, 'col': 1},
      {'house': 7, 'row': 3, 'col': 2},
      {'house': 6, 'row': 3, 'col': 3},
    ];

    return Stack(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 1,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: 16,
          itemBuilder: (context, index) {
            if (index >= gridPositions.length) return const SizedBox.shrink();

            final position = gridPositions[index];
            if (position == null) {
              // Empty center cells
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.transparent),
                ),
              );
            }

            final houseNumber = position['house'] as int;
            final planetsInHouse = houseAssignments[houseNumber] ?? [];

            return _buildNavamsaHouseTile(
              houseNumber,
              planetsInHouse,
              isVerySmallScreen,
            );
          },
        ),

        // Center overlay with chart name
        /*Center(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmallScreen ? 12 : 16,
              vertical: isVerySmallScreen ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primaryColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              chartTitle,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ),*/
      ],
    );
  }

// Build individual house tile for Navamsa
  Widget _buildNavamsaHouseTile(
      int houseNumber,
      List<Map<String, dynamic>> planets,
      bool isVerySmallScreen,
      ) {
    // Get planet abbreviations
    final planetAbbreviations = planets
        .map((p) => p['abbreviation']?.toString() ?? '')
        .where((abbr) => abbr.isNotEmpty)
        .toList();

    // Get zodiac sign name from current_sign number
    final zodiacSignName = _getZodiacSignName(planets.isNotEmpty ? planets.first['current_sign'] : null);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.secondaryColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Zodiac Sign Name
          /*Text(
            zodiacSignName.isNotEmpty ? zodiacSignName : 'House $houseNumber',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 9 : 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),*/

          // Planets in this house
          if (planetAbbreviations.isNotEmpty)
            Text(
              planetAbbreviations.join(', '),
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          else
            Text(
              '-',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade400,
              ),
            ),

          // House number
          /*Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'H$houseNumber',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 8 : 9,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryColor,
              ),
            ),
          ),*/
        ],
      ),
    );
  }

  String _getZodiacSignName(dynamic signNumber) {
    if (signNumber == null) return '';

    final signNum = signNumber is int ? signNumber : int.tryParse(signNumber.toString());
    if (signNum == null) return '';

    final signs = {
      1: 'Aries', 2: 'Taurus', 3: 'Gemini', 4: 'Cancer',
      5: 'Leo', 6: 'Virgo', 7: 'Libra', 8: 'Scorpio',
      9: 'Sagittarius', 10: 'Capricorn', 11: 'Aquarius', 12: 'Pisces'
    };

    return signs[signNum] ?? '';
  }

  Widget _buildRasiBox(int signNumber, List<Map<String, dynamic>>? planets) {
    // Get zodiac sign name from the first planet in this sign, or use empty
    String zodiacName = '';
    if (planets?.isNotEmpty == true) {
      // Find the first planet that has zodiac_sign_name
      for (final planet in planets!) {
        if (planet['zodiac_sign_name'] != null) {
          zodiacName = planet['zodiac_sign_name'];
          break;
        }
      }
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        color: Colors.grey[50],
      ),
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Text(
            //   'House $signNumber',
            //   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
            // ),
            // if (zodiacName.isNotEmpty)
            //   Text(
            //     zodiacName,
            //     style: const TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.w500),
            //   ),
            const SizedBox(height: 4),
            if (planets != null && planets.isNotEmpty)
              Column(
                children: planets
                    .map((p) => Text(
                  p['localized_name'] ?? 'Unknown',
                  style: TextStyle(
                    fontSize: 8,
                    color: _getPlanetColor(p['localized_name']),
                    fontWeight: FontWeight.w500,
                  ),
                ))
                    .toList(),
              ),
            if (planets == null || planets.isEmpty)
              const Text(
                '',
                style: TextStyle(fontSize: 8, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Color _getPlanetColor(String? planetName) {
    switch (planetName) {
      case 'Sun':
        return Colors.orange;
      case 'Moon':
        return Colors.lightBlue;
      case 'Mars':
        return Colors.red;
      case 'Mercury':
        return Colors.green;
      case 'Jupiter':
        return Colors.purple;
      case 'Venus':
        return Colors.pink;
      case 'Saturn':
        return Colors.brown;
      case 'Rahu':
        return Colors.grey;
      case 'Ketu':
        return Colors.black;
      case 'Ascendant':
        return Colors.blue;
      default:
        return Colors.black;
    }
  }

  Widget _buildRasiChartSection(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Astrology Charts',
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 16
                        : isSmallScreen
                        ? 18
                        : 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                Icon(
                  Icons.fullscreen,
                  color: const Color(0xFF2D3748),
                  size: isVerySmallScreen ? 20 : 24,
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Tabs
            Container(
              height: isVerySmallScreen ? 36 : 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                BorderRadius.circular(isVerySmallScreen ? 18 : 20),
              ),
              child: TabBar(
                controller: _chartTabController,
                isScrollable: true,
                indicator: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius:
                  BorderRadius.circular(isVerySmallScreen ? 18 : 20),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade600,
                tabs: const [
                  Tab(text: 'Rasi'),
                  Tab(text: 'Navamsa (D9)'),
                  Tab(text: 'D10'),
                  // Tab(text: 'Shadbala'),
                ],
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Style toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('South Indian'),
                  selected: _selectedIndianStyle == 'South Indian Style',
                  onSelected: (v) {
                    if (v) {
                      setState(() => _selectedIndianStyle = 'South Indian Style');
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('North Indian'),
                  selected: _selectedIndianStyle == 'North Indian Style',
                  onSelected: (v) {
                    if (v) {
                      setState(() => _selectedIndianStyle = 'North Indian Style');
                    }
                  },
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Chart tab views
            SizedBox(
              height: 319,
              child: TabBarView(
                controller: _chartTabController,
                children: [
                  // 🌟 Rasi chart (main)
                  SingleChildScrollView(
                    child: _buildChartPartView('rasi', isVerySmallScreen),
                  ),

                  // Navamsa (D9)
                  SingleChildScrollView(
                    child: _buildChartPartView('navamsa', isVerySmallScreen),
                  ),

                  // D10
                  SingleChildScrollView(
                    child: _buildChartPartView('d10', isVerySmallScreen),
                  ),

                  // Shadbala
                  // SingleChildScrollView(
                  //   child: _buildChartPartView('shadbala', isVerySmallScreen),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanetAbbreviations(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Planet Abbreviations',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Wrap(
              spacing: isVerySmallScreen ? 12 : 16,
              runSpacing: isVerySmallScreen ? 8 : 12,
              children: planetAbbreviations.map((planet) {
                final planetMap = planet as Map<String, dynamic>;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isVerySmallScreen ? 8 : 12,
                    vertical: isVerySmallScreen ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: planetMap['color'].withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                    border: Border.all(
                      color: planetMap['color'].withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        planetMap['abbreviation'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 10 : 12,
                          fontWeight: FontWeight.bold,
                          color: planetMap['color'],
                        ),
                      ),
                      SizedBox(width: isVerySmallScreen ? 2 : 4),
                      Text(
                        planetMap['fullName'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 10 : 12,
                          color: planetMap['color'],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInsights(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: const Color(0xFF2D3748),
                  size: isVerySmallScreen ? 20 : 24,
                ),
                SizedBox(width: isVerySmallScreen ? 8 : 12),
                Text(
                  'Quick Insights',
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 6 : 8),
            Text(
              'Key highlights from your chart',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            ...quickInsights.map((insight) {
              final insightMap = insight as Map<String, dynamic>;
              return Container(
                margin: EdgeInsets.only(bottom: isVerySmallScreen ? 8 : 12),
                padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      insightMap['title'],
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 12 : 14,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    Text(
                      insightMap['value'],
                      style: TextStyle(
                        fontSize: isVerySmallScreen
                            ? 12
                            : isSmallScreen
                                ? 14
                                : 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildChartActions(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chart Actions',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: isVerySmallScreen ? 12 : 16,
              crossAxisSpacing: isVerySmallScreen ? 12 : 16,
              children: chartActions.map((action) {
                final actionMap = action as Map<String, dynamic>;
                return Container(
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  decoration: BoxDecoration(
                    color: actionMap['color'].withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                    border: Border.all(
                      color: actionMap['color'].withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        actionMap['icon'],
                        color: actionMap['color'],
                        size: isVerySmallScreen ? 28 : 32,
                      ),
                      SizedBox(height: isVerySmallScreen ? 6 : 8),
                      Text(
                        actionMap['title'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 12 : 14,
                          fontWeight: FontWeight.bold,
                          color: actionMap['color'],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: isVerySmallScreen ? 2 : 4),
                      Text(
                        actionMap['subtitle'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 10 : 12,
                          color: actionMap['color'].withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Helpers to match design (house and center tiles)
  Widget _buildChartHouse(
      String houseNumber, String planets, bool isVerySmallScreen) {
    return GestureDetector(
      onTap: () {
        final msg = planets.isNotEmpty
            ? 'House $houseNumber\nPlanets: $planets'
            : 'House $houseNumber';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.primaryColor, width: 2),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              houseNumber,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              planets,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 9 : 11,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedHouse(
    String houseNumber,
    List<Map<String, dynamic>> planets,
    bool isVerySmallScreen,
  ) {
    Color colorFor(String name) {
      final n = name.toString().trim().toLowerCase();
      switch (n) {
        case 'sun':
          return Colors.orange;
        case 'moon':
          return Colors.blue;
        case 'mars':
          return Colors.red;
        case 'mercury':
          return Colors.green;
        case 'jupiter':
          return Colors.purple;
        case 'venus':
          return Colors.pink;
        case 'saturn':
          return Colors.grey;
        case 'rahu':
          return Colors.black87;
        case 'ketu':
          return Colors.brown;
        default:
          return AppTheme.secondaryColor;
      }
    }

    String abbr(String name) {
      final n = name.toString().trim().toLowerCase();
      const map = {
        'sun': 'Su',
        'moon': 'Mo',
        'mars': 'Ma',
        'mercury': 'Me',
        'jupiter': 'Ju',
        'venus': 'Ve',
        'saturn': 'Sa',
        'rahu': 'Ra',
        'ketu': 'Ke',
      };
      if (map.containsKey(n)) return map[n]!;
      return name.isNotEmpty ? name.substring(0, name.length.clamp(0, 2)) : '';
    }

    String degStr(dynamic v) {
      if (v == null) return '';
      if (v is num) return '${v.toStringAsFixed(1)}°';
      final d = double.tryParse(v.toString());
      return d != null ? '${d.toStringAsFixed(1)}°' : '';
    }

    // Compose planet detail lines
    List<Widget> detailRows = [];
    for (final p in planets) {
      final name = (p['name'] ?? p['planet'] ?? '').toString();
      final deg = p['fullDegree'] ?? p['degree'] ?? p['deg'];
      final sign = p['name'] ??
          p['sign'] ??
          p['rasi'] ??
          p['zodiac'] ??
          p['zodiac_sign'];
      final nak = p['nakshatra'] ?? p['star'];
      final dignity = p['dignity'] ?? p['status'];
      final retroRaw = p['retrograde'] ?? p['is_retrograde'] ?? p['ret'];
      final isRetro =
          retroRaw == true || retroRaw?.toString().toLowerCase() == 'true';
      final display = [
        if (deg != null) degStr(deg),
        if (sign != null && sign.toString().isNotEmpty) sign.toString(),
        if (nak != null && nak.toString().isNotEmpty) nak.toString(),
        if (dignity != null && dignity.toString().isNotEmpty)
          'Dignity: ${dignity.toString()}',
        if (isRetro) 'R',
      ].where((e) => e.toString().isNotEmpty).join(' • ');

      detailRows.add(
        Container(
          margin: EdgeInsets.only(bottom: isVerySmallScreen ? 6 : 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Colored dot for planet
              Container(
                width: isVerySmallScreen ? 8 : 10,
                height: isVerySmallScreen ? 8 : 10,
                margin: EdgeInsets.only(top: 6, right: 8),
                decoration: BoxDecoration(
                  color: colorFor(name),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${abbr(name)} • $name',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 11 : 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    if (display.isNotEmpty)
                      Text(
                        display,
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 10 : 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryColor, width: 2),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // House header
          Row(
            children: [
              Text(
                'House $houseNumber',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.secondaryColor,
                ),
              ),
              const SizedBox(width: 6),
              if (houseNumber == '1')
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isVerySmallScreen ? 4 : 6,
                    vertical: isVerySmallScreen ? 1 : 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Asc',
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 9 : 10,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (detailRows.isEmpty)
            Text(
              '-',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 11,
                color: Colors.grey,
              ),
            )
          else
            ...detailRows,
        ],
      ),
    );
  }

  // Compact house/sign tile: show sign number + planet abbreviations + label (dynamic house name or sign) inside the square
  Widget _buildCompactHouse(
    String displayNumber, // sign number to show in box (e.g., 12, 1, 2, ...)
    List<String> abbrs,
    bool isVerySmallScreen,
    List<Map<String, dynamic>> details, {
    String? tapHouseNumber, // optional: house number used for details sheet
    String? signName, // optional: sign name to render inside the box
    String?
        labelOverride, // optional: explicit label from API (e.g., "Ascendant")
    bool showPlanetsInLabel = false,
  }) {
    return GestureDetector(
      onTap: () => _showHouseDetails(
        tapHouseNumber ?? displayNumber,
        details,
        isVerySmallScreen,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.primaryColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: EdgeInsets.all(isVerySmallScreen ? 6 : 8),
        child: Stack(
          children: [
            // Top-left sign number badge
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isVerySmallScreen ? 4 : 6,
                  vertical: isVerySmallScreen ? 2 : 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  displayNumber,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 9 : 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ),
            ),
            // Planet abbreviations (name) inside the box
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  top: isVerySmallScreen ? 16 : 18,
                  right: isVerySmallScreen ? 2 : 4,
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    abbrs.isEmpty ? '-' : abbrs.join(', '),
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 9 : 10,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            // Bottom-left label: prefer explicit API label (e.g., "Ascendant"), then optional planet names, finally sign name
            () {
              final planetNamesLabel = details
                  .map(
                      (p) => (p['name'] ?? p['planet'] ?? '').toString().trim())
                  .where((s) => s.isNotEmpty)
                  .join(', ');
              final labelText =
                  (labelOverride != null && labelOverride!.isNotEmpty)
                      ? labelOverride!
                      : (showPlanetsInLabel && planetNamesLabel.isNotEmpty)
                          ? planetNamesLabel
                          : (signName ?? '');
              if (labelText.isEmpty) return const SizedBox.shrink();
              return Positioned(
                left: 0,
                bottom: 0,
                child: Padding(
                  padding: EdgeInsets.only(
                      right: isVerySmallScreen ? 2 : 4,
                      bottom: isVerySmallScreen ? 1 : 2),
                  child: Text(
                    labelText,
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 8 : 9,
                      color: const Color(0xFF2D3748),
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }(),
            // Info hint in bottom-right to view full house details
            Positioned(
              right: 0,
              bottom: 0,
              child: Icon(
                Icons.info_outline,
                size: isVerySmallScreen ? 12 : 14,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHouseDetails(
    String houseNumber,
    List<Map<String, dynamic>> details,
    bool isVerySmallScreen,
  ) {
    String planetSymbol(String name) {
      switch (name.toLowerCase()) {
        case 'sun':
          return '☉';
        case 'moon':
          return '☽';
        case 'mars':
          return '♂';
        case 'mercury':
          return '☿';
        case 'jupiter':
          return '♃';
        case 'venus':
          return '♀';
        case 'saturn':
          return '♄';
        case 'rahu':
          return '☊';
        case 'ketu':
          return '☋';
        default:
          return '•';
      }
    }

    String abbr(String name) {
      final n = name.toLowerCase();
      const map = {
        'sun': 'Su',
        'moon': 'Mo',
        'mars': 'Ma',
        'mercury': 'Me',
        'jupiter': 'Ju',
        'venus': 'Ve',
        'saturn': 'Sa',
        'rahu': 'Ra',
        'ketu': 'Ke',
      };
      return map[n] ??
          (name.isNotEmpty
              ? name.substring(0, name.length > 2 ? 2 : name.length)
              : '');
    }

    String degStr(dynamic v) {
      if (v == null) return '';
      if (v is num) return '${v.toStringAsFixed(1)}°';
      final d = double.tryParse(v.toString());
      return d != null ? '${d.toStringAsFixed(1)}°' : '';
    }

    String zodiacSymbol(String sign) {
      final s = sign.toLowerCase();
      if (s.contains('aries')) return '♈';
      if (s.contains('taurus')) return '♉';
      if (s.contains('gemini')) return '♊';
      if (s.contains('cancer')) return '♋';
      if (s.contains('leo')) return '♌';
      if (s.contains('virgo')) return '♍';
      if (s.contains('libra')) return '♎';
      if (s.contains('scorpio')) return '♏';
      if (s.contains('sagittarius')) return '♐';
      if (s.contains('capricorn')) return '♑';
      if (s.contains('aquarius')) return '♒';
      if (s.contains('pisces')) return '♓';
      return '';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'House $houseNumber',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (houseNumber == '1')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Asc',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: controller,
                      itemCount: details.isEmpty ? 1 : details.length,
                      separatorBuilder: (_, __) =>
                          Divider(color: Colors.grey.shade200),
                      itemBuilder: (_, idx) {
                        if (details.isEmpty) {
                          return const Text('No planetary data for this house');
                        }
                        final p = details[idx];
                        final name =
                            (p['name'] ?? p['planet'] ?? '').toString();
                        final deg = p['fullDegree'] ?? p['degree'] ?? p['deg'];
                        final sign = p['name'] ??
                            p['sign'] ??
                            p['rasi'] ??
                            p['zodiac'] ??
                            p['zodiac_sign'];
                        final nak = p['nakshatra'] ?? p['star'];
                        final dignity = p['dignity'] ?? p['status'];
                        final retroRaw =
                            p['retrograde'] ?? p['is_retrograde'] ?? p['ret'];
                        final isRetro = retroRaw == true ||
                            retroRaw?.toString().toLowerCase() == 'true';

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppTheme.primaryGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  planetSymbol(name),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$name (${abbr(name)})',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      if (deg != null)
                                        Chip(
                                          label: Text(degStr(deg)),
                                          backgroundColor: Colors.grey.shade100,
                                          labelStyle:
                                              const TextStyle(fontSize: 12),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      if (sign != null &&
                                          sign.toString().isNotEmpty)
                                        Chip(
                                          label: Text(
                                              '${zodiacSymbol(sign.toString())} ${sign.toString()}'),
                                          backgroundColor: Colors.grey.shade100,
                                          labelStyle:
                                              const TextStyle(fontSize: 12),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      if (nak != null &&
                                          nak.toString().isNotEmpty)
                                        Chip(
                                          label: Text(nak.toString()),
                                          backgroundColor: Colors.grey.shade100,
                                          labelStyle:
                                              const TextStyle(fontSize: 12),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      if (dignity != null &&
                                          dignity.toString().isNotEmpty)
                                        Chip(
                                          label: Text(
                                              'Dignity: ${dignity.toString()}'),
                                          backgroundColor: Colors.grey.shade100,
                                          labelStyle:
                                              const TextStyle(fontSize: 12),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      if (isRetro)
                                        Chip(
                                          label: const Text('R'),
                                          backgroundColor: Colors.grey.shade100,
                                          labelStyle:
                                              const TextStyle(fontSize: 12),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

Widget _buildCenterBox(String title, String subtitle, bool isVerySmallScreen) {
  // Simplified center: plain label per request
  return Center(
    child: Text(
      'Rasi Chart',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: isVerySmallScreen ? 12 : 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2D3748),
      ),
    ),
  );
}

// Painter for North-Indian diamond layout
class _NorthIndianPainter extends CustomPainter {
  final Color lineColor;
  _NorthIndianPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = lineColor.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Outer square
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(rect, paintLine);

    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Corners
    final tl = Offset(0, 0);
    final tr = Offset(w, 0);
    final bl = Offset(0, h);
    final br = Offset(w, h);

    // Midpoints
    final tm = Offset(w / 2, 0);
    final bm = Offset(w / 2, h);
    final lm = Offset(0, h / 2);
    final rm = Offset(w, h / 2);

    // Diagonals corner-to-corner (X)
    canvas.drawLine(tl, br, paintLine);
    canvas.drawLine(tr, bl, paintLine);

    // Lines from midpoints to center (forming side diamonds)
    canvas.drawLine(tm, center, paintLine); // top mid -> center
    canvas.drawLine(rm, center, paintLine); // right mid -> center
    canvas.drawLine(bm, center, paintLine); // bottom mid -> center
    canvas.drawLine(lm, center, paintLine); // left mid -> center
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
