import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dashboard/theme/app_theme.dart';
import 'package:flutter_dashboard/views/rasi_chart_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/navigation_utils.dart';

class DetailedAnalysisView extends StatefulWidget {
  final dynamic profile;
  const DetailedAnalysisView({super.key, this.profile});

  @override
  State<DetailedAnalysisView> createState() => _DetailedAnalysisViewState();
}

class _DetailedAnalysisViewState extends State<DetailedAnalysisView> {
  bool _isPersonalityExpanded = false;
  bool _isCareerExpanded = false;
  bool _isDashaExpanded = true;
  bool _isRemediesExpanded = false;
  bool _isYearlyExpanded = false;
  String? birthDate;
  String? birthTime;
  String? birthPlace;
  String? name;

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

  @override
  void initState() {
    super.initState();
    _fetchPersonProfile(widget.profile);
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
                  // Consistent back navigation control on subpages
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
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (context) => RasiChartView(
                            //       profile: _getProfileData(), // You'll need to implement this
                            //     ),
                            //   ),
                            // );
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                                color: const Color(0xFFFCD34D).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16)),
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
                  _buildReportSection(
                    icon: FontAwesomeIcons.user,
                    iconBgColor: const Color(0xFFFCD34D),
                    title: 'Personality Analysis',
                    subtitle: 'Deep psychological insights',
                    isExpanded: _isPersonalityExpanded,
                    onTap: () => setState(
                            () => _isPersonalityExpanded = !_isPersonalityExpanded),
                    content: Container(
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
                      child: const Text(
                          'Your Sun-Mercury conjunction in Aries reveals a dynamic personality with exceptional leadership qualities.',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReportSection(
                    icon: FontAwesomeIcons.briefcase,
                    iconBgColor: const Color(0xFFFCD34D),
                    title: 'Career & Finance',
                    subtitle: 'Professional destiny analysis',
                    isExpanded: _isCareerExpanded,
                    onTap: () =>
                        setState(() => _isCareerExpanded = !_isCareerExpanded),
                    content: Container(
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
                      child: const Text(
                          'Your 10th lord placement indicates exceptional success in leadership roles.',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReportSection(
                    icon: FontAwesomeIcons.clock,
                    iconBgColor: const Color(0xFF7C3AED),
                    title: 'Your Dasha-Bhukti Journey',
                    subtitle: 'Planetary periods and life phases',
                    isExpanded: _isDashaExpanded,
                    onTap: () =>
                        setState(() => _isDashaExpanded = !_isDashaExpanded),
                    content: Column(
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
                          child: const Column(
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
                                    child: Text('Rahu Mahadasha → Moon Bhukti',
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
                                            child: Text('Ra',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                    FontWeight.bold))),
                                        SizedBox(height: 8),
                                        Text('2018-2036',
                                            style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold)),
                                        Text('Current',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey)),
                                      ],
                                    ),
                                    SizedBox(width: 16),
                                    Opacity(
                                      opacity: 0.6,
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                              radius: 20,
                                              backgroundColor:
                                              Color(0xFFF59E0B),
                                              child: Text('Ju',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                      FontWeight.bold))),
                                          SizedBox(height: 8),
                                          Text('2036-2052',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold)),
                                          Text('Next',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey)),
                                        ],
                                      ),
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
                                      CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Color(0xFF7C3AED),
                                          child: Text('Ra',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight:
                                                  FontWeight.bold))),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          const Text('Rahu Mahadasha',
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          Text('2018 - 2036 (18 years)',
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
                              const Text(
                                  'Period of transformation, foreign connections, and unconventional success.',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.white70)),
                              const SizedBox(height: 12),
                              Container(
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
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReportSection(
                    icon: FontAwesomeIcons.leaf,
                    iconBgColor: const Color(0xFF10B981),
                    title: 'Remedial Measures',
                    subtitle: 'Personalized solutions for challenges',
                    isExpanded: _isRemediesExpanded,
                    onTap: () => setState(
                            () => _isRemediesExpanded = !_isRemediesExpanded),
                    content: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFFECFDF5), Color(0xFFF0FDFA)]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF10B981).withOpacity(0.2)),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: const Text(
                          'Based on your chart analysis, here are personalized remedies to enhance positive influences and mitigate challenges.',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReportSection(
                    icon: FontAwesomeIcons.calendarAlt,
                    iconBgColor: const Color(0xFF3B82F6),
                    title: 'Yearly Predictions',
                    subtitle: 'Year-wise detailed forecast',
                    isExpanded: _isYearlyExpanded,
                    onTap: () =>
                        setState(() => _isYearlyExpanded = !_isYearlyExpanded),
                    content: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF)]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF3B82F6).withOpacity(0.2)),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: const Text(
                          '2024 - Current Year: Major breakthrough expected in Q4. New opportunities in leadership roles.',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ),
                  ),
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

  Widget _buildChartHouse(String houseNumber, String planets) {
    // Zodiac sign names mapped by sign number (1..12)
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
    // You'll need to get the profile data - adjust this based on your data structure
    final profileData = _getProfileData();

    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchRasiChartData(profileData),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Container(
            height: 200,
            child: Center(
              child: Text('Error loading chart: ${snapshot.error}'),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data == null) {
          return Container(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No chart data available'),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {}); // Retry
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        } else {
          final chartData = snapshot.data!;
          return _buildRasiChartFromFirebase(chartData, false);
        }
      },
    );
  }

// Helper method to get profile data - adjust based on your data structure
  Map<String, dynamic> _getProfileData() {
    // This should return the profile data you want to use
    // You might need to pass this data to DetailedAnalysisView or fetch it
    return {
      'name': 'Priya Sharma',
      'dob': '15 March 1995',
      'tob': '10:30 AM',
      'birth_place': 'Mumbai, Maharashtra, India',
      // Add other required profile fields
    };
  }
Future<Map<String, dynamic>?> _fetchRasiChartData(
    Map<String, dynamic> profile,
) async {
  try {
    final profileId = widget.profile;
    if (profileId == null) return null;

    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    if (userId == null || userId.isEmpty) {
      debugPrint('❌ No user ID available');
      return null;
    }

    final docId = '${userId}_${profileId}';

    final docSnapshot = await FirebaseFirestore.instance
        .collection('astrology_dashboard_extras')
        .doc(docId)
        .get();

    if (!docSnapshot.exists) {
      debugPrint("⚠️ No firebase data available, using local fallback.");
      return null; // allow fallback
    }

    final data = docSnapshot.data();
    if (data == null || !data.containsKey('planets_extended')) {
      debugPrint("⚠️ planets_extended missing, using fallback.");
      return null; // allow fallback
    }

    return Map<String, dynamic>.from(data['planets_extended']);
  } catch (e) {
    debugPrint('❌ Error fetching Rasi chart: $e');
    return null; // allow fallback
  }
}


// Build the Rasi chart from Firebase data
  Widget _buildRasiChartFromFirebase(Map<String, dynamic> data, bool isVerySmallScreen) {
    final planets = data['output'] ?? {};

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
        }
      }
    });

    return _buildDynamicSouthIndianRasiChart(houseAssignments, isVerySmallScreen);
  }

// South Indian chart layout
  Widget _buildDynamicSouthIndianRasiChart(
      Map<int, List<Map<String, dynamic>>> houseAssignments,
      bool isVerySmallScreen
      ) {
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

    return Container(
      height: 350, // Fixed height for the chart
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

// Individual house tile
  Widget _buildHouseTile(
      int houseNumber,
      List<Map<String, dynamic>> planets,
      bool isVerySmallScreen,
      ) {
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
            /*Text(
              'H$houseNumber',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(height: 4),*/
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

// Planet abbreviation helper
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
