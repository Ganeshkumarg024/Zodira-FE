import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dashboard/theme/app_theme.dart';
import 'package:flutter_dashboard/views/rasi_chart_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/navigation_utils.dart';

class DetailedAnalysisView extends StatefulWidget {
  final dynamic profile;
  final String rulingPlanet;
  const DetailedAnalysisView({super.key, required this.profile, required this.rulingPlanet});

  @override
  State<DetailedAnalysisView> createState() => _DetailedAnalysisViewState();
}

class _DetailedAnalysisViewState extends State<DetailedAnalysisView> {
  bool _isPersonalityExpanded = false;
  bool _isCareerExpanded = false;
  bool _isHealthExpanded = false;
  bool _isOverallExpanded = false;
  bool _isDashaExpanded = true;
  bool _isYearlyExpanded = false;
  String? birthDate;
  String? birthTime;
  String? birthPlace;
  String? name;

  // Report sections data
  Map<String, dynamic> _reportSections = {};
  bool _isLoadingReportData = true;

  Future<Map<String, dynamic>?> _fetchPersonProfile(String profileId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('person_profiles')
          .doc(profileId)
          .get();

      print("doc---${doc.data()}");

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;

        setState(() {
          birthDate = data['birth_date'] ?? 'Unknown';
          birthTime = data['birth_time'] ?? 'Unknown';
          birthPlace = data['birth_place'] ?? 'Unknown';
          name = data['name'] ?? 'Unknown';
        });

        print('Date of Birth: $birthDate');
        print('Time of Birth: $birthTime');
        print('Place of Birth: $birthPlace');
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching person profile: $e');
      return null;
    }
  }

  String? currentMainPlanet;
  String? currentSubPlanet;
  String? currentPeriod;
  String? currentMainPeriod; // 🌞 For main planet period

  Future<Map<String, dynamic>> _fetchRasiData() async {
    try {
      // final profileId =
          // "1wXda64pXOeetueoUjBqUZwBQTH2_a80e324b-540f-424b-a58e-944caf81074c";
      final profileId =  widget.profile?['id']?.toString();  // for release
      final doc = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(profileId)
          .get();

      if (!doc.exists) throw Exception('Profile not found for $profileId');

      final data = Map<String, dynamic>.from(doc.data() ?? {});
      final vimsottari = Map<String, dynamic>.from(data['vimsottari'] ?? {});

      dynamic outputData = vimsottari['output'];
      late Map<String, dynamic> output;

      if (outputData is String) {
        output = jsonDecode(outputData);
      } else if (outputData is Map) {
        output = Map<String, dynamic>.from(outputData);
      } else {
        output = {};
      }

      print("✅ Output fetched: $output");

      // 🔍 Find the current main & sub planet
      final now = DateTime.now();

      output.forEach((mainPlanet, subPlanets) {
        final subMap = Map<String, dynamic>.from(subPlanets);
        subMap.forEach((subPlanet, details) {
          final start = DateTime.parse(details['start_time']);
          final end = DateTime.parse(details['end_time']);

          if (now.isAfter(start) && now.isBefore(end)) {
            currentMainPlanet = mainPlanet;
            currentSubPlanet = subPlanet;
            currentPeriod = "${start.year}-${end.year}";
          }
        });
      });

      // 🌟 If we found a current main planet, find its overall period
      if (currentMainPlanet != null) {
        final mainMap = Map<String, dynamic>.from(output[currentMainPlanet]!);

        // Find earliest and latest dates within this main planet
        final startDates = mainMap.values
            .map((v) => DateTime.parse(v['start_time']))
            .toList();
        final endDates = mainMap.values
            .map((v) => DateTime.parse(v['end_time']))
            .toList();

        final minStart = startDates.reduce((a, b) => a.isBefore(b) ? a : b);
        final maxEnd = endDates.reduce((a, b) => a.isAfter(b) ? a : b);

        currentMainPeriod = "${minStart.year}-${maxEnd.year}";
      }

      if (currentMainPlanet != null && currentSubPlanet != null) {
        print("🪐 Current Dasha Period:");
        print("Main Planet: $currentMainPlanet");
        print("Main Period: $currentMainPeriod");
        print("Sub Planet:  $currentSubPlanet");
        print("Sub Period:  $currentPeriod");
      } else {
        print("⚠️ No active period found for current date $now");
      }

      return output;
    } catch (e) {
      debugPrint('Error fetching Firestore data: $e');
      rethrow;
    }
  }


  // Function to upload initial report sections data (call this once)
  Future<void> _uploadInitialReportData() async {
    try {
      final reportData = {
        'personality_analysis': {
          'title': 'Personality Analysis',
          'subtitle': 'Deep psychological insights',
          'content': 'Your Sun-Mercury conjunction in Aries reveals a dynamic personality with exceptional leadership qualities.',
          'icon': 'user',
        },
        'career_finance': {
          'title': 'Career & Finance',
          'subtitle': 'Professional destiny analysis',
          'content': 'Your 10th lord placement indicates exceptional success in leadership roles.',
          'icon': 'briefcase',
        },
        'health_insights': {
          'title': 'Health Insights',
          'subtitle': 'Wellness and vitality forecast',
          'content': 'Based on planetary alignments, your constitution is generally robust. Pay attention to digestive health during Mars transits.',
          'icon': 'heartbeat',
        },
        'overall_predictions': {
          'title': 'Overall Predictions',
          'subtitle': 'Holistic life overview',
          'content': 'The upcoming Jupiter transit promises a period of growth and expansion in personal and professional spheres. Expect new learning opportunities.',
          'icon': 'star',
        },
        'dasha_bhukti': {
          'title': 'Your Dasha-Bhukti Journey',
          'subtitle': 'Planetary periods and life phases',
          'content': 'Period of transformation, foreign connections, and unconventional success.',
          'icon': 'clock',
        },
        'yearly_predictions': {
          'title': 'Yearly Predictions',
          'subtitle': 'Year-wise detailed forecast',
          'content': '2024 - Current Year: Major breakthrough expected in Q4. New opportunities in leadership roles.',
          'icon': 'calendarAlt',
        },
        'last_updated': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('detailed_analysis')
          .doc(widget.profile)
          .set(reportData);

      print('Initial report data uploaded successfully!');
      _fetchReportData(); // Refresh data after upload
    } catch (e) {
      print('Error uploading initial report data: $e');
    }
  }

  // Function to fetch report sections data from Firebase
  Future<void> _fetchReportData() async {
    try {
      setState(() {
        _isLoadingReportData = true;
      });

      final doc = await FirebaseFirestore.instance
          .collection('detailed_analysis')
          .doc(widget.profile)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _reportSections = doc.data()!;
          _isLoadingReportData = false;
        });
      } else {
        setState(() {
          _isLoadingReportData = false;
        });
        // If no data exists, you can upload initial data here or show default
        print('No report data found in Firebase');
      }
    } catch (e) {
      print('Error fetching report data: $e');
      setState(() {
        _isLoadingReportData = false;
      });
    }
  }
  late Future<Map<String, dynamic>> _rasiDataFuture;


  @override
  void initState() {
    super.initState();
    _fetchPersonProfile(widget.profile);
    _fetchReportData();
    _rasiDataFuture = _fetchRasiData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                border: Border(
                    bottom: BorderSide(
                        color: const Color(0xFFFCD34D).withOpacity(0.3))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => NavigationUtils.goBackOrDashboard(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCD34D).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(FontAwesomeIcons.arrowLeft,
                          color: Colors.grey, size: 16),
                    ),
                  ),
                  const Text('Detailed Analysis',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                            Text('Share functionality would open here'))),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCD34D).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(FontAwesomeIcons.shareAlt,
                          color: Colors.grey, size: 16),
                    ),
                  ),
                ],
              ),
            ),

            // Profile context
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFFCD34D), Color(0xFFF59E0B)]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFFFCD34D).withOpacity(0.2),
                        blurRadius: 25,
                        offset: const Offset(0, 10))
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Stack(
                  children: [
                    const Positioned(
                        right: -32,
                        top: -32,
                        child: CircleAvatar(
                            radius: 40, backgroundColor: Colors.white24)),
                    const Positioned(
                        right: -16,
                        top: -16,
                        child: CircleAvatar(
                            radius: 24, backgroundColor: Colors.white24)),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Image.network(
                                      'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-1.jpg',
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$name',
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                    const SizedBox(height: 4),
                                    const Text('Deep Analysis Report',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70)),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20)),
                              child: const Row(
                                children: [
                                  Icon(FontAwesomeIcons.star,
                                      color: Colors.white, size: 12),
                                  SizedBox(width: 4),
                                  Text('Premium',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Date of Birth',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text('$birthDate',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Time of Birth',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text('$birthTime',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Place of Birth',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text('$birthPlace',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Chart section
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFCD34D), width: 2),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Rasi Chart',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black)),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RasiChartView(
                                  profile: widget.profile,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCD34D).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(FontAwesomeIcons.expand,
                                color: Color(0xFFF59E0B), size: 14),
                          ),
                        ),
                      ],
                    ),
                    // Rasi Chart Widget - This is the main addition
                    _buildDetailedRasiChart(),

                    const SizedBox(height: 12),
                    const Text(
                        'Tap on any house to view detailed planet analysis',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ),

            // Report sections
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                children: [
                  if (_isLoadingReportData)
                    _buildLoadingReportSections()
                  else
                    ..._buildReportSectionsFromFirebase(),

                  // Debug button to upload initial data (remove in production)
                  if (_reportSections.isEmpty) ...[
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _uploadInitialReportData,
                      child: const Text('Upload Initial Report Data to Firebase'),
                    ),
                  ],
                ],
              ),
            ),

            // Action buttons
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _downloadPDF,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFFFCD34D), width: 2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FontAwesomeIcons.download,
                              color: Color(0xFFF59E0B)),
                          SizedBox(width: 8),
                          Text('Download PDF',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF59E0B))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                            Text('Share functionality would open here'))),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFCD34D), Color(0xFFF59E0B)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFFFCD34D).withOpacity(0.3),
                              blurRadius: 25,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FontAwesomeIcons.share, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Share Report',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingReportSections() {
    return Column(
      children: [
        for (int i = 0; i < 5; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFEF3C7)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 16,
                        color: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 12,
                        color: Colors.grey.shade200,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 16,
                  height: 16,
                  color: Colors.grey.shade200,
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _buildReportSectionsFromFirebase() {
    final sections = [
      {
        'key': 'personality_analysis',
        'icon': FontAwesomeIcons.user,
        'iconBgColor': const Color(0xFFFCD34D),
        'isExpanded': _isPersonalityExpanded,
        'onTap': () => setState(() => _isPersonalityExpanded = !_isPersonalityExpanded),
      },
      {
        'key': 'career_finance',
        'icon': FontAwesomeIcons.briefcase,
        'iconBgColor': const Color(0xFFFCD34D),
        'isExpanded': _isCareerExpanded,
        'onTap': () => setState(() => _isCareerExpanded = !_isCareerExpanded),
      },
      {
        'key': 'health_insights',
        'icon': FontAwesomeIcons.heartbeat,
        'iconBgColor': const Color(0xFFEF4444),
        'isExpanded': _isHealthExpanded,
        'onTap': () => setState(() => _isHealthExpanded = !_isHealthExpanded),
      },
      {
        'key': 'overall_predictions',
        'icon': FontAwesomeIcons.star,
        'iconBgColor': const Color(0xFF10B981),
        'isExpanded': _isOverallExpanded,
        'onTap': () => setState(() => _isOverallExpanded = !_isOverallExpanded),
      },
      {
        'key': 'dasha_bhukti',
        'icon': FontAwesomeIcons.clock,
        'iconBgColor': const Color(0xFF7C3AED),
        'isExpanded': _isDashaExpanded,
        'onTap': () => setState(() => _isDashaExpanded = !_isDashaExpanded),
      },
      {
        'key': 'yearly_predictions',
        'icon': FontAwesomeIcons.calendarAlt,
        'iconBgColor': const Color(0xFF3B82F6),
        'isExpanded': _isYearlyExpanded,
        'onTap': () => setState(() => _isYearlyExpanded = !_isYearlyExpanded),
      },
    ];

    return sections.map((section) {
      final key = section['key'] as String;
      final sectionData = _reportSections[key] as Map<String, dynamic>?;

      if (sectionData == null) {
        return const SizedBox.shrink();
      }

      return Column(
        children: [
          _buildReportSection(
            icon: section['icon'] as IconData,
            iconBgColor: section['iconBgColor'] as Color,
            title: sectionData['title'] ?? 'Title',
            subtitle: sectionData['subtitle'] ?? 'Subtitle',
            isExpanded: section['isExpanded'] as bool,
            onTap: section['onTap'] as VoidCallback,
            content: _buildSectionContent(key, sectionData['content'] ?? 'Content not available'),
          ),
          const SizedBox(height: 16),
        ],
      );
    }).toList();
  }

  Widget _buildSectionContent(String sectionKey, String content) {
    switch (sectionKey) {
      case 'dasha_bhukti':
        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)]),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFFFCD34D), width: 2),
              ),
              padding: const EdgeInsets.all(16),
              child:  Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                          radius: 6,
                          backgroundColor: Color(0xFFF59E0B)),
                      SizedBox(width: 8),
                      Text('Currently Running: ',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      Expanded(
                        child: Text(widget.rulingPlanet,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF59E0B))),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Column(
                          children: [
                            CircleAvatar(
                                radius: 20,
                                backgroundColor: Color(0xFF7C3AED),
                                child: Text('$currentSubPlanet',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,))),
                            SizedBox(height: 8),
                            Text('$currentPeriod',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                            Text('Current',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFCD34D),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color:
                      const Color(0xFFFCD34D).withOpacity(0.3),
                      blurRadius: 25,
                      offset: const Offset(0, 8))
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                         /* CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(0xFF7C3AED),
                              child: Text('Ra',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight:
                                      FontWeight.bold))),
                          const SizedBox(width: 12),*/
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text('$currentMainPlanet Mahadasha',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              Text('$currentMainPeriod',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white
                                          .withOpacity(0.9))),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          const Text('ACTIVE',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(content,
                      style: TextStyle(
                          fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 12),
                  /*Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCD34D),
                      borderRadius: BorderRadius.circular(8),
                      border: Border(
                          left: BorderSide(
                              color: const Color(0xFFF59E0B),
                              width: 3)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                                radius: 12,
                                backgroundColor: Color(0xFFE5E7EB),
                                child: Text('Mo',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 8))),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text('Moon Bhukti',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                Text('Jan 2024 - Aug 2025',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white70)),
                              ],
                            ),
                          ],
                        ),
                        const Icon(FontAwesomeIcons.chevronRight,
                            color: Colors.white, size: 12),
                      ],
                    ),
                  ),*/
                ],
              ),
            ),
          ],
        );
      default:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              const Color(0xFFFCD34D).withOpacity(0.05),
              const Color(0xFFF59E0B).withOpacity(0.05)
            ]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color(0xFFFCD34D).withOpacity(0.2)),
          ),
          padding: const EdgeInsets.all(16),
          child: Text(content,
              style: const TextStyle(fontSize: 14, color: Colors.grey)),
        );
    }
  }

  // ... Keep all your existing methods (_buildChartHouse, _buildCenterBox,
  // _buildDetailedRasiChart, _getProfileData, _fetchRasiChartData,
  // _buildRasiChartFromFirebase, _buildDynamicSouthIndianRasiChart,
  // _buildHouseTile, _getPlanetAbbreviation, _buildReportSection, _downloadPDF)
  // These remain unchanged from your original code

  Widget _buildChartHouse(String houseNumber, String planets) {
    // ... your existing implementation
    const signNames = {
      1: 'Aries',
      2: 'Taurus',
      3: 'Gemini',
      4: 'Cancer',
      5: 'Leo',
      6: 'Virgo',
      7: 'Libra',
      8: 'Scorpio',
      9: 'Sagittarius',
      10: 'Capricorn',
      11: 'Aquarius',
      12: 'Pisces',
    };
    final signNo = int.tryParse(houseNumber) ?? 0;
    final signName = signNames[signNo] ?? '';

    return GestureDetector(
      onTap: () {
        String message = planets.isNotEmpty
            ? 'House $houseNumber (${signName.isNotEmpty ? signName : 'Unknown'})\nPlanets: $planets\n\nDetailed Analysis:\n• Planet strength and dignity\n• Aspects received and given\n• Significations and effects\n• Remedial measures\n• Transit influences'
            : 'House $houseNumber (${signName.isNotEmpty ? signName : 'Unknown'})\nNo planets present\n\nDetailed Analysis:\n• House lord placement\n• Aspects on the house\n• Significations affected\n• Transit influences\n• Activation periods';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFCD34D), width: 2),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(houseNumber,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF59E0B))),
            const SizedBox(height: 2),
            if (signName.isNotEmpty)
              Text(signName,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748)),
                  overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(planets,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterBox(String title, String subtitle) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          const Color(0xFFFCD34D).withOpacity(0.2),
          const Color(0xFFF59E0B).withOpacity(0.2)
        ]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF59E0B))),
          Text(subtitle,
              style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDetailedRasiChart() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchRasiChartData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 350,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Container(
            height: 350,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error loading chart: ${snapshot.error}'),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {});
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data == null) {
          return Container(
            height: 350,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No Rasi chart data available.'),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      _fetchRasiChartData().then((newData) {
                        if (newData != null) {
                          setState(() {});
                        }
                      });
                    },
                    child: Text('Retry Fetch Rasi'),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Make sure your birth chart has been generated',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        } else {
          final chartData = snapshot.data!;
          _debugChartData(chartData);
          return _buildDynamicSouthIndianRasiChartFromFirebase(chartData, false);
        }
      },
    );
  }

  void _debugChartData(Map<String, dynamic> data) {
    debugPrint('🔍 [DETAILED_ANALYSIS] Chart data keys: ${data.keys}');

    if (data.containsKey('output')) {
      final output = data['output'];
      if (output is Map) {
        debugPrint('🔍 [DETAILED_ANALYSIS] Output has ${output.length} entries');
        output.forEach((key, value) {
          if (value is Map) {
            debugPrint('🪐 $key: house=${value['house_number']}, sign=${value['zodiac_sign_name']}');
          }
        });
      }
    }
  }

  Widget _buildDynamicSouthIndianRasiChartFromFirebase(Map<String, dynamic> data, bool isVerySmallScreen) {
    final planets = data['output'] ?? {};

    debugPrint('🔍 [DETAILED_ANALYSIS] Building chart with ${planets.length} planets');

    // Create house assignments based on actual Firebase data
    final Map<int, List<Map<String, dynamic>>> houseAssignments = {};
    for (int i = 1; i <= 12; i++) {
      houseAssignments[i] = [];
    }

    // Assign planets to houses based on their actual house_number from Firebase
    planets.forEach((planetKey, planetData) {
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
          debugPrint('✅ Planet $planetKey assigned to house $houseNum');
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
      {'house': 12, 'row': 0, 'col': 0},
      {'house': 1, 'row': 0, 'col': 1},
      {'house': 2, 'row': 0, 'col': 2},
      {'house': 3, 'row': 0, 'col': 3},
      {'house': 11, 'row': 1, 'col': 0},
      null,
      null,
      {'house': 4, 'row': 1, 'col': 3},
      {'house': 10, 'row': 2, 'col': 0},
      null,
      null,
      {'house': 5, 'row': 2, 'col': 3},
      {'house': 9, 'row': 3, 'col': 0},
      {'house': 8, 'row': 3, 'col': 1},
      {'house': 7, 'row': 3, 'col': 2},
      {'house': 6, 'row': 3, 'col': 3},
    ];

    return Container(
      height: 350,
      child: Stack(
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
                return const SizedBox.shrink();
              }

              final houseNumber = position['house'] as int;
              final planetsInHouse = houseAssignments[houseNumber] ?? [];

              return _buildHouseTile(
                houseNumber,
                planetsInHouse,
                isVerySmallScreen,
              );
            },
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getProfileData() {
    return {
      'name': 'Priya Sharma',
      'dob': '15 March 1995',
      'tob': '10:30 AM',
      'birth_place': 'Mumbai, Maharashtra, India',
    };
  }

  Future<Map<String, dynamic>?> _fetchRasiChartData() async {
    try {
      final profileId = widget.profile?.toString();
      if (profileId == null || profileId.isEmpty) {
        debugPrint('❌ [DETAILED_ANALYSIS] No profile ID available');
        return null;
      }

      // From your logs, we know the exact document ID format
      final docId = 'XpesW4EVgHew14KUdw3bV7H2Qrs1_$profileId';
      debugPrint('🔄 [DETAILED_ANALYSIS] Fetching Rasi data for docId: $docId');

      final doc = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(docId)
          .get();

      if (!doc.exists) {
        debugPrint('❌ [DETAILED_ANALYSIS] No document found for docId: $docId');
        return null;
      }

      final data = doc.data();
      if (data == null || !data.containsKey('planets_extended')) {
        debugPrint('❌ [DETAILED_ANALYSIS] No planets_extended data found');
        return null;
      }

      debugPrint('✅ [DETAILED_ANALYSIS] Successfully fetched Rasi chart data');
      return Map<String, dynamic>.from(data['planets_extended']);
    } catch (e) {
      debugPrint('❌ [DETAILED_ANALYSIS] Error fetching Rasi chart data: $e');
      return null;
    }
  }

  Widget _buildRasiChartFromFirebase(Map<String, dynamic> data, bool isVerySmallScreen) {
    final planets = data['output'] ?? {};

    final Map<int, List<Map<String, dynamic>>> houseAssignments = {};
    for (int i = 1; i <= 12; i++) {
      houseAssignments[i] = [];
    }

    planets.forEach((planetKey, planetData) {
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
        }
      }
    });

    return _buildDynamicSouthIndianRasiChart(houseAssignments, isVerySmallScreen);
  }

  Widget _buildDynamicSouthIndianRasiChart(
      Map<int, List<Map<String, dynamic>>> houseAssignments,
      bool isVerySmallScreen
      ) {
    final gridPositions = [
      {'house': 12, 'row': 0, 'col': 0},
      {'house': 1, 'row': 0, 'col': 1},
      {'house': 2, 'row': 0, 'col': 2},
      {'house': 3, 'row': 0, 'col': 3},
      {'house': 11, 'row': 1, 'col': 0},
      null,
      null,
      {'house': 4, 'row': 1, 'col': 3},
      {'house': 10, 'row': 2, 'col': 0},
      null,
      null,
      {'house': 5, 'row': 2, 'col': 3},
      {'house': 9, 'row': 3, 'col': 0},
      {'house': 8, 'row': 3, 'col': 1},
      {'house': 7, 'row': 3, 'col': 2},
      {'house': 6, 'row': 3, 'col': 3},
    ];

    return Container(
      height: 350,
      child: Stack(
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
                return const SizedBox.shrink();
              }

              final houseNumber = position['house'] as int;
              final planetsInHouse = houseAssignments[houseNumber] ?? [];

              return _buildHouseTile(
                houseNumber,
                planetsInHouse,
                isVerySmallScreen,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHouseTile(
      int houseNumber,
      List<Map<String, dynamic>> planets,
      bool isVerySmallScreen,
      ) {
    // Get planet abbreviations
    final planetAbbreviations = planets
        .map((p) => p['abbreviation']?.toString() ?? '')
        .where((abbr) => abbr.isNotEmpty)
        .toList();

    return GestureDetector(
      onTap: () {
        String message = planetAbbreviations.isNotEmpty
            ? 'House $houseNumber\nPlanets: ${planetAbbreviations.join(', ')}'
            : 'House $houseNumber\nNo planets present';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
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
          ],
        ),
      ),
    );
  }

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
        return planetName.length >= 2 ? planetName.substring(0, 2) : planetName;
    }
  }

  Widget _buildReportSection(
      {required IconData icon,
        required Color iconBgColor,
        required String title,
        required String subtitle,
        required bool isExpanded,
        required VoidCallback onTap,
        required Widget content}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color:
            isExpanded ? const Color(0xFFFCD34D) : const Color(0xFFFEF3C7)),
        boxShadow: isExpanded
            ? [
          BoxShadow(
              color: const Color(0xFFFCD34D).withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ]
            : [],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: iconBgColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(icon, color: iconBgColor, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black)),
                          const SizedBox(height: 4),
                          Text(subtitle,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                      isExpanded
                          ? FontAwesomeIcons.chevronUp
                          : FontAwesomeIcons.chevronDown,
                      color: Colors.grey,
                      size: 16),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: content),
          if (isExpanded) const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _downloadPDF() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Detailed Analysis PDF Generated!\n\nYour comprehensive horoscope report has been downloaded.')));
  }
}