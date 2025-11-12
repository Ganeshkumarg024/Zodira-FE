import 'package:flutter/material.dart';
import '../models/marriage_matching_models.dart'; // Import horoscope models
import '../theme/app_theme.dart';
import 'rasi_chart_view.dart';
import '../utils/navigation_utils.dart';

class HoroscopeReportView extends StatefulWidget {
  final dynamic profile;
  final Map<String, dynamic>? firebaseData; // Add this parameter

  const HoroscopeReportView({super.key, this.profile, this.firebaseData}); // Update constructor

  @override
  State<HoroscopeReportView> createState() => _HoroscopeReportViewState();
}

class _HoroscopeReportViewState extends State<HoroscopeReportView> {
  // Mock data for demonstration
  late List<dynamic> horoscopeSections;
  late List<dynamic> rasiChartCells;

  @override
  void initState() {
    super.initState();
    _initializeMockData();
  }

  void _initializeMockData() {
    horoscopeSections = [
      {
        'title': 'Strengths & Challenges',
        'subtitle': 'Core traits and characteristics',
        'textContent':
            'You possess strong leadership qualities and natural charisma that draws people towards you. Your determination and focus help you achieve your goals consistently.',
        'insights': [
          {
            'title': 'Leadership',
            'description': 'Natural born leader',
            'icon': Icons.star
          },
          {
            'title': 'Communication',
            'description': 'Excellent speaker',
            'icon': Icons.chat
          },
        ],
      },
      {
        'title': 'Career Insights',
        'subtitle': 'Professional path and opportunities',
        'textContent':
            'Your career will flourish in leadership roles and creative fields. Consider entrepreneurship or management positions that allow you to utilize your innovative thinking.',
        'insights': [
          {
            'title': 'Entrepreneurship',
            'description': 'Business success',
            'icon': Icons.business
          },
          {
            'title': 'Innovation',
            'description': 'Creative solutions',
            'icon': Icons.lightbulb
          },
        ],
      },
      {
        'title': 'Health Insights',
        'subtitle': 'Wellness and vitality',
        'textContent':
            'Focus on maintaining balance in your lifestyle. Regular exercise and stress management will help you stay healthy and energetic.',
        'insights': [
          {
            'title': 'Vitality',
            'description': 'Strong energy levels',
            'icon': Icons.favorite
          },
          {
            'title': 'Balance',
            'description': 'Work-life harmony',
            'icon': Icons.balance
          },
        ],
      },
      {
        'title': 'Relationships',
        'subtitle': 'Love and connections',
        'textContent':
            'You form deep, meaningful connections with others. Your loyal and caring nature makes you an excellent partner and friend.',
        'insights': [
          {
            'title': 'Loyalty',
            'description': 'Deep commitment',
            'icon': Icons.favorite_border
          },
          {
            'title': 'Empathy',
            'description': 'Understanding nature',
            'icon': Icons.people
          },
        ],
      },
      {
        'title': 'Overall Predictions',
        'subtitle': 'Future outlook',
        'textContent':
            'The coming year brings opportunities for growth and success. Stay focused on your goals and maintain positive relationships.',
        'insights': [
          {
            'title': 'Growth',
            'description': 'Personal development',
            'icon': Icons.trending_up
          },
          {
            'title': 'Success',
            'description': 'Achievement ahead',
            'icon': Icons.emoji_events
          },
        ],
      },
    ];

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
        'hasStar': false,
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
        'planet': 'Ke',
        'isActive': false,
        'hasStar': false,
        'hasMoon': false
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
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildAppBar(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildProfileSummary(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildRasiChart(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildViewFullChartButton(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildPersonalityOverview(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildInsightsSections(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildDeepAnalysis(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildActionButtons(isVerySmallScreen, isSmallScreen),
              SizedBox(height: isVerySmallScreen ? 20 : 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: EdgeInsets.fromLTRB(
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Consistent back navigation
            SizedBox(
              width: isVerySmallScreen ? 28 : 32,
              height: isVerySmallScreen ? 28 : 32,
              child: IconButton(
                tooltip: 'Back',
                onPressed: () => NavigationUtils.goBackOrDashboard(context),
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: isVerySmallScreen ? 16 : 18,
                ),
              ),
            ),
            Text(
              'Horoscope Report',
              style: TextStyle(
                fontSize: isVerySmallScreen
                    ? 16
                    : isSmallScreen
                        ? 18
                        : 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Container(
              width: isVerySmallScreen ? 32 : 40,
              height: isVerySmallScreen ? 32 : 40,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius:
                    BorderRadius.circular(isVerySmallScreen ? 20 : 24),
              ),
              child: Icon(
                Icons.share,
                color: Colors.white,
                size: isVerySmallScreen ? 20 : 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSummary(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: isVerySmallScreen ? 15 : 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: isVerySmallScreen ? 30 : 40,
                  backgroundImage:
                      NetworkImage(widget.profile['profilePicUrl']),
                  onBackgroundImageError: (_, __) => Icon(
                    Icons.person,
                    size: isVerySmallScreen ? 30 : 40,
                  ),
                ),
                SizedBox(width: isVerySmallScreen ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile['name'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 18
                              : isSmallScreen
                                  ? 20
                                  : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.profile['primaryProfileStatus'],
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 12
                              : isSmallScreen
                                  ? 14
                                  : 16,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: isVerySmallScreen ? 20 : 24,
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildProfileDetail('Date of Birth', widget.profile['dob'],
                isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 8 : 12),
            _buildProfileDetail('Time of Birth', widget.profile['tob'],
                isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 8 : 12),
            _buildProfileDetail('Place of Birth', widget.profile['pob'],
                isVerySmallScreen, isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetail(
      String label, String value, bool isVerySmallScreen, bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isVerySmallScreen ? 12 : 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isVerySmallScreen
                ? 12
                : isSmallScreen
                    ? 14
                    : 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildRasiChart(bool isVerySmallScreen, bool isSmallScreen) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rasi Chart',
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
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            Stack(
              children: [
                // Chart container
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.lightGradient,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primaryColor, width: 2),
                  ),
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  child: GridView.count(
                    crossAxisCount: 4,
                    crossAxisSpacing: isVerySmallScreen ? 6 : 10,
                    mainAxisSpacing: isVerySmallScreen ? 6 : 10,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildChartHouse('12', 'Ke', isVerySmallScreen),
                      _buildChartHouse('1', 'Su, Me', isVerySmallScreen),
                      _buildChartHouse('2', 'Ve', isVerySmallScreen),
                      _buildChartHouse('3', '', isVerySmallScreen),
                      _buildChartHouse('11', 'Ma', isVerySmallScreen),
                      _buildCenterBox('RASI', 'CHART', isVerySmallScreen),
                      _buildCenterBox('BIRTH', 'CHART', isVerySmallScreen),
                      _buildChartHouse('4', 'Mo', isVerySmallScreen),
                      _buildChartHouse('10', '', isVerySmallScreen),
                      _buildChartHouse('9', 'Ju', isVerySmallScreen),
                      _buildChartHouse('8', '', isVerySmallScreen),
                      _buildChartHouse('7', 'Sa', isVerySmallScreen),
                      _buildChartHouse('6', 'Ra', isVerySmallScreen),
                      _buildChartHouse('5', '', isVerySmallScreen),
                    ],
                  ),
                ),
                // Floating pager pill
                Positioned(
                  bottom: isVerySmallScreen ? 8 : 12,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(isVerySmallScreen ? 18 : 22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isVerySmallScreen ? 8 : 12,
                        vertical: isVerySmallScreen ? 4 : 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.chevron_left),
                            color: Colors.grey,
                            iconSize: isVerySmallScreen ? 18 : 22,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          SizedBox(width: isVerySmallScreen ? 8 : 12),
                          Text(
                            '39 / 67',
                            style: TextStyle(
                              fontSize: isVerySmallScreen ? 12 : 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          SizedBox(width: isVerySmallScreen ? 8 : 12),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.chevron_right),
                            color: Colors.grey,
                            iconSize: isVerySmallScreen ? 18 : 22,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Text(
              'Tap on any house to view detailed planet analysis',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isVerySmallScreen ? 12 : 16,
                      vertical: isVerySmallScreen ? 8 : 12,
                    ),
                  ),
                  child: Text(
                    'Rasi Chart',
                    style: TextStyle(
                      fontSize: isVerySmallScreen
                          ? 12
                          : isSmallScreen
                              ? 13
                              : 14,
                    ),
                  ),
                ),
                SizedBox(width: isVerySmallScreen ? 12 : 16),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isVerySmallScreen ? 12 : 16,
                      vertical: isVerySmallScreen ? 8 : 12,
                    ),
                  ),
                  child: Text(
                    'Birth Chart',
                    style: TextStyle(
                      fontSize: isVerySmallScreen
                          ? 12
                          : isSmallScreen
                              ? 13
                              : 14,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            // Pager moved into floating pill overlay; keep space minimal here.
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalityOverview(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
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
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            title: Row(
              children: [
                Icon(
                  Icons.person,
                  color: const Color(0xFF2D3748),
                  size: isVerySmallScreen ? 20 : 24,
                ),
                SizedBox(width: isVerySmallScreen ? 8 : 12),
                Text(
                  'Personality Overview',
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(left: isVerySmallScreen ? 28 : 36),
              child: Text(
                'Core traits and characteristics',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 14,
                  color: Colors.grey,
                ),
              ),
            ),
            trailing: Icon(
              Icons.keyboard_arrow_down,
              color: const Color(0xFF2D3748),
              size: isVerySmallScreen ? 20 : 24,
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (horoscopeSections[0]
                          as Map<String, dynamic>)['textContent'],
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 14 : 16,
                        color: const Color(0xFF2D3748),
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: isVerySmallScreen ? 16 : 24),
                    Row(
                      children: ((horoscopeSections[0]
                                  as Map<String, dynamic>)['insights']
                              as List<dynamic>)
                          .map((insight) {
                        final insightMap = insight as Map<String, dynamic>;
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: isVerySmallScreen ? 2 : 4),
                            padding: EdgeInsets.all(isVerySmallScreen ? 8 : 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(
                                  isVerySmallScreen ? 8 : 12),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  insightMap['icon'],
                                  color: AppTheme.primaryColor,
                                  size: isVerySmallScreen ? 20 : 24,
                                ),
                                SizedBox(height: isVerySmallScreen ? 6 : 8),
                                Text(
                                  insightMap['title'],
                                  style: TextStyle(
                                    fontSize: isVerySmallScreen ? 10 : 12,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                                SizedBox(height: isVerySmallScreen ? 2 : 4),
                                Text(
                                  insightMap['description'],
                                  style: TextStyle(
                                    fontSize: isVerySmallScreen ? 8 : 10,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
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

  Widget _buildInsightsSections(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        children: horoscopeSections.skip(1).map((section) {
          final sectionMap = section as Map<String, dynamic>;
          return Container(
            margin: EdgeInsets.only(bottom: isVerySmallScreen ? 12 : 16),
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
            child: Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Row(
                  children: [
                    Icon(
                      _getSectionIcon(sectionMap['title']),
                      color: const Color(0xFF2D3748),
                      size: isVerySmallScreen ? 20 : 24,
                    ),
                    SizedBox(width: isVerySmallScreen ? 8 : 12),
                    Text(
                      sectionMap['title'],
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: EdgeInsets.only(left: isVerySmallScreen ? 28 : 36),
                  child: Text(
                    sectionMap['subtitle'],
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 12 : 14,
                      color: Colors.grey,
                    ),
                  ),
                ),
                trailing: Icon(
                  Icons.keyboard_arrow_down,
                  color: const Color(0xFF2D3748),
                  size: isVerySmallScreen ? 20 : 24,
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
                    child: Text(
                      sectionMap['textContent'],
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 14 : 16,
                        color: const Color(0xFF2D3748),
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getSectionIcon(String title) {
    switch (title) {
      case 'Career Insights':
        return Icons.work;
      case 'Health Insights':
        return Icons.favorite;
      case 'Relationships':
        return Icons.favorite_border;
      case 'Overall Predictions':
        return Icons.warning;
      default:
        return Icons.info;
    }
  }

  Widget _buildDeepAnalysis(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: isVerySmallScreen ? 15 : 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.star,
                  color: Colors.white,
                  size: isVerySmallScreen ? 20 : 24,
                ),
                SizedBox(width: isVerySmallScreen ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Get Deep Analysis',
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 16
                              : isSmallScreen
                                  ? 18
                                  : 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 2 : 4),
                      Text(
                        'Unlock detailed predictions & remedies',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 12 : 14,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: isVerySmallScreen ? 12 : 16,
              crossAxisSpacing: isVerySmallScreen ? 12 : 16,
              children: [
                _buildFeatureItem('Detailed Dasha Analysis', isVerySmallScreen,
                    isSmallScreen),
                _buildFeatureItem(
                    'Remedies & Solutions', isVerySmallScreen, isSmallScreen),
                _buildFeatureItem('Gemstone Recommendations', isVerySmallScreen,
                    isSmallScreen),
                _buildFeatureItem(
                    'Mantra & Yantra', isVerySmallScreen, isSmallScreen),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Cost',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹299',
                      style: TextStyle(
                        fontSize: isVerySmallScreen
                            ? 14
                            : isSmallScreen
                                ? 16
                                : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Wallet Balance',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '₹2,580',
                      style: TextStyle(
                        fontSize: isVerySmallScreen
                            ? 14
                            : isSmallScreen
                                ? 16
                                : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            SizedBox(
              width: double.infinity,
              height: isVerySmallScreen ? 44 : 50,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: Icon(
                  Icons.lock_open,
                  color: Colors.white,
                  size: isVerySmallScreen ? 18 : 20,
                ),
                label: Text(
                  'Unlock Deep Analysis',
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
      String text, bool isVerySmallScreen, bool isSmallScreen) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          color: Colors.white.withOpacity(0.8),
          size: isVerySmallScreen ? 16 : 20,
        ),
        SizedBox(width: isVerySmallScreen ? 6 : 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 10 : 12,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViewFullChartButton(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: SizedBox(
        width: double.infinity,
        height: isVerySmallScreen ? 44 : 50,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RasiChartView(profile: widget.profile,firebaseData: widget.firebaseData,),
              ),
            );
          },
          icon: Icon(
            Icons.fullscreen,
            color: Colors.white,
            size: isVerySmallScreen ? 18 : 20,
          ),
          label: Text(
            'View Full Rasi Chart',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
            ),
            padding:
                EdgeInsets.symmetric(vertical: isVerySmallScreen ? 12 : 16),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: Icon(
                Icons.download_for_offline,
                color: Colors.grey,
                size: isVerySmallScreen ? 18 : 20,
              ),
              label: Text(
                'Download PDF',
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 13
                          : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding:
                    EdgeInsets.symmetric(vertical: isVerySmallScreen ? 12 : 16),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                ),
                side: const BorderSide(color: Colors.grey),
              ),
            ),
          ),
          SizedBox(width: isVerySmallScreen ? 12 : 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(
                Icons.share,
                color: Colors.white,
                size: isVerySmallScreen ? 18 : 20,
              ),
              label: Text(
                'Share Report',
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 13
                          : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding:
                    EdgeInsets.symmetric(vertical: isVerySmallScreen ? 12 : 16),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helpers to match design (house and center tiles)
  Widget _buildChartHouse(
      String houseNumber, String planets, bool isVerySmallScreen) {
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
        final msg = planets.isNotEmpty
            ? 'House $houseNumber (${signName.isNotEmpty ? signName : 'Unknown'})\nPlanets: $planets'
            : 'House $houseNumber (${signName.isNotEmpty ? signName : 'Unknown'})';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.primaryColor, width: 2),
        ),
        padding: EdgeInsets.all(isVerySmallScreen ? 8 : 10),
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
            if (signName.isNotEmpty) ...[
              SizedBox(height: isVerySmallScreen ? 2 : 3),
              Text(
                signName,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 9 : 10,
                  color: const Color(0xFF2D3748),
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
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

  Widget _buildCenterBox(
      String title, String subtitle, bool isVerySmallScreen) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.lightGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 11 : 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.secondaryColor,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 9 : 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
