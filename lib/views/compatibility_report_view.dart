import 'package:flutter/material.dart';
import '../models/marriage_matching_models.dart';
import '../theme/app_theme.dart';

/// Custom widget for displaying star ratings
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final Color color;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 20.0,
    this.color = AppTheme.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        double starValue = rating - index;
        IconData iconData;

        if (starValue >= 1.0) {
          iconData = Icons.star;
        } else if (starValue >= 0.5) {
          iconData = Icons.star_half;
        } else {
          iconData = Icons.star_border;
        }

        return Icon(
          iconData,
          size: size,
          color: color,
        );
      }),
    );
  }
}

class CompatibilityReportView extends StatelessWidget {
  final MarriageMatch match;

  const CompatibilityReportView({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildAppBar(context, isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildProfileCards(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildCompatibilityScore(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildCompatibilityCharts(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildCompatibilityDetails(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildCharacterProfiles(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildCompatibilityComparison(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildNakshatraPorutham(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildFinalVerdict(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            _buildActionButtons(isVerySmallScreen, isSmallScreen),
            SizedBox(height: isVerySmallScreen ? 20 : 32),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context, bool isVerySmallScreen, bool isSmallScreen) {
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
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: isVerySmallScreen ? 40 : 48,
                height: isVerySmallScreen ? 40 : 48,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 20 : 24),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: isVerySmallScreen ? 20 : 24,
                ),
              ),
            ),
            Text(
              'Marriage Matching',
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
            Container(
              width: isVerySmallScreen ? 40 : 48,
              height: isVerySmallScreen ? 40 : 48,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius:
                    BorderRadius.circular(isVerySmallScreen ? 20 : 24),
              ),
              child: Icon(
                Icons.bookmark_outline,
                color: Colors.white,
                size: isVerySmallScreen ? 20 : 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCards(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Row(
        children: [
          Expanded(
            child: _buildProfileCard(match.femaleProfile, AppTheme.pinkColor,
                isVerySmallScreen, isSmallScreen),
          ),
          SizedBox(width: isVerySmallScreen ? 12 : 16),
          Expanded(
            child: _buildProfileCard(match.maleProfile, AppTheme.blueColor,
                isVerySmallScreen, isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(MarriagePersonProfile profile, Color color,
      bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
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
          Container(
            width: isVerySmallScreen ? 60 : 80,
            height: isVerySmallScreen ? 60 : 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              profile.gender == Gender.female ? Icons.female : Icons.male,
              color: Colors.white,
              size: isVerySmallScreen ? 30 : 40,
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          Text(
            profile.name,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 2 : 4),
          Text(
            profile.gender == Gender.female ? 'Female' : 'Male',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 12 : 14,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          Text(
            'DOB: ${profile.birthDate?.day}/${profile.birthDate?.month}/${profile.birthDate?.year}\n'
            'Time: ${profile.birthTime?.hour}:${profile.birthTime?.minute.toString().padLeft(2, '0')}\n'
            'Place: ${profile.birthPlace}\n'
            'Nakshatra: ${profile.zodiacSign}',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 10 : 12,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityScore(bool isVerySmallScreen, bool isSmallScreen) {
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
            Icon(
              Icons.favorite,
              color: Colors.white,
              size: isVerySmallScreen ? 36 : 48,
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Text(
              'Compatibility Score',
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
            SizedBox(height: isVerySmallScreen ? 6 : 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${match.overallScore}',
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 36 : 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '/36',
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 18 : 24,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Container(
              height: isVerySmallScreen ? 6 : 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(isVerySmallScreen ? 3 : 4),
                color: Colors.white.withOpacity(0.3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: match.overallScore / 36,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 3 : 4),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildScoreDetail('Ashtakoota', '${match.overallScore}/36',
                    isVerySmallScreen, isSmallScreen),
                _buildScoreDetail(
                    'Nakshatra', '8/10', isVerySmallScreen, isSmallScreen),
                _buildScoreDetail(
                    'Overall', 'Excellent', isVerySmallScreen, isSmallScreen),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreDetail(
      String label, String value, bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 12 : 16,
        vertical: isVerySmallScreen ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 16 : 20),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 10 : 12,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 2 : 4),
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
      ),
    );
  }

  Widget _buildCompatibilityCharts(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Compatibility Charts',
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
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isVerySmallScreen ? 8 : 12,
                  vertical: isVerySmallScreen ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor,
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.compare_arrows,
                      color: Colors.white,
                      size: isVerySmallScreen ? 14 : 16,
                    ),
                    SizedBox(width: isVerySmallScreen ? 2 : 4),
                    Text(
                      'Compare',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isVerySmallScreen ? 12 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          Container(
            padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFEF3C7),
                  Color(0xFFFCD34D),
                ],
              ),
              borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: isVerySmallScreen ? 15 : 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        "${match.femaleProfile.name}'s Chart",
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 14 : 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 8 : 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildChartNumber('12', AppTheme.pinkColor,
                              isVerySmallScreen, isSmallScreen),
                          _buildChartNumber('1', AppTheme.blueColor,
                              isVerySmallScreen, isSmallScreen),
                          _buildChartNumber('2', AppTheme.successColor,
                              isVerySmallScreen, isSmallScreen),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: isVerySmallScreen ? 16 : 24),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        "${match.maleProfile.name}'s Chart",
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 14 : 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 8 : 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildChartNumber('12', AppTheme.pinkColor,
                              isVerySmallScreen, isSmallScreen),
                          _buildChartNumber('1', AppTheme.blueColor,
                              isVerySmallScreen, isSmallScreen),
                          _buildChartNumber('2', AppTheme.successColor,
                              isVerySmallScreen, isSmallScreen),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartNumber(
      String number, Color color, bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      width: isVerySmallScreen ? 32 : 40,
      height: isVerySmallScreen ? 32 : 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 6 : 8),
        border: Border.all(color: color, width: isVerySmallScreen ? 1.5 : 2),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            fontSize: isVerySmallScreen
                ? 12
                : isSmallScreen
                    ? 14
                    : 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildCompatibilityDetails(
      bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Compatibility Details',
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
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          _buildDetailCard(
              'Varna',
              '1/1',
              'Excellent match in caste compatibility',
              isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard(
              'Vashya',
              '2/2',
              'Strong attraction and dominance harmony',
              isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard(
              'Tara',
              '3/3',
              'Perfect star compatibility for longevity',
              isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard('Yoni', '4/4', 'Ideal nature and temperament match',
              isVerySmallScreen, isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard(
              'Graha Maitri',
              '5/5',
              'Excellent planetary friendship',
              isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard('Gana', '6/6', 'Perfect temperament compatibility',
              isVerySmallScreen, isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard(
              'Bhakoot',
              '7/7',
              'Excellent love and romance compatibility',
              isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          _buildDetailCard(
              'Nadi',
              '8/8',
              'Perfect health and progeny compatibility',
              isVerySmallScreen,
              isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildDetailCard(String title, String score, String description,
      bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
        border: Border.all(
          color: AppTheme.successColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 2 : 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 12 : 14,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmallScreen ? 8 : 12,
              vertical: isVerySmallScreen ? 4 : 6,
            ),
            decoration: BoxDecoration(
              color: AppTheme.successColor,
              borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
            ),
            child: Text(
              score,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterProfiles(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person,
                color: const Color(0xFF2D3748),
                size: isVerySmallScreen ? 20 : 24,
              ),
              SizedBox(width: isVerySmallScreen ? 6 : 8),
              Text(
                'Character Profiles',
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
            ],
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          Row(
            children: [
              Expanded(
                child: _buildCharacterCard(
                  'Groom',
                  AppTheme.blueColor,
                  [
                    {
                      'trait': 'Temperament',
                      'desc': 'Calm and composed nature'
                    },
                    {
                      'trait': 'Career outlook',
                      'desc': 'Ambitious and focused'
                    },
                    {
                      'trait': 'Emotional nature',
                      'desc': 'Stable and supportive'
                    },
                    {
                      'trait': 'Family values',
                      'desc': 'Traditional and respectful'
                    },
                    {'trait': 'Spirituality', 'desc': 'Moderately spiritual'},
                  ],
                  isVerySmallScreen,
                  isSmallScreen,
                ),
              ),
              SizedBox(width: isVerySmallScreen ? 12 : 16),
              Expanded(
                child: _buildCharacterCard(
                  'Bride',
                  AppTheme.pinkColor,
                  [
                    {'trait': 'Temperament', 'desc': 'Warm and nurturing'},
                    {
                      'trait': 'Career outlook',
                      'desc': 'Balanced work-life approach'
                    },
                    {
                      'trait': 'Emotional nature',
                      'desc': 'Expressive and caring'
                    },
                    {'trait': 'Family values', 'desc': 'Strong family bonds'},
                    {'trait': 'Spirituality', 'desc': 'Deeply spiritual'},
                  ],
                  isVerySmallScreen,
                  isSmallScreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterCard(
      String title,
      Color color,
      List<Map<String, String>> traits,
      bool isVerySmallScreen,
      bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 8 : 12),
          ...traits.map((trait) => Padding(
                padding: EdgeInsets.only(bottom: isVerySmallScreen ? 6 : 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trait['trait']!,
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 12 : 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: isVerySmallScreen ? 1 : 2),
                    Text(
                      trait['desc']!,
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCompatibilityComparison(
      bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.scale,
                color: const Color(0xFF2D3748),
                size: isVerySmallScreen ? 20 : 24,
              ),
              SizedBox(width: isVerySmallScreen ? 6 : 8),
              Text(
                'Compatibility Comparison',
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
            ],
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          Container(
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
                Container(
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(isVerySmallScreen ? 12 : 16),
                      topRight: Radius.circular(isVerySmallScreen ? 12 : 16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Aspect',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Groom',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3748),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Bride',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3748),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                // Rows
                _buildComparisonRow('Temperament', 'Calm & composed',
                    'Warm & nurturing', isVerySmallScreen, isSmallScreen),
                _buildComparisonRow('Emotional Nature', 'Stable & supportive',
                    'Expressive & caring', isVerySmallScreen, isSmallScreen),
                _buildComparisonRow('Career Focus', 'Ambitious & driven',
                    'Balanced approach', isVerySmallScreen, isSmallScreen),
                _buildComparisonRow('Family Values', 'Traditional',
                    'Strong bonds', isVerySmallScreen, isSmallScreen),
                _buildComparisonRow('Spirituality', 'Moderate',
                    'Deep spiritual', isVerySmallScreen, isSmallScreen),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String aspect, String groomDesc, String brideDesc,
      bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              aspect,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2D3748),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              groomDesc,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: const Color(0xFF6B7280),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              brideDesc,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 10 : 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNakshatraPorutham(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.nightlight_round,
                color: const Color(0xFF2D3748),
                size: isVerySmallScreen ? 20 : 24,
              ),
              SizedBox(width: isVerySmallScreen ? 6 : 8),
              Text(
                'Nakshatra Porutham',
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
            ],
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          _buildPoruthamCard('Dina', 'Good compatibility', true,
              isVerySmallScreen, isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 6 : 8),
          _buildPoruthamCard('Gana', 'Excellent match', true, isVerySmallScreen,
              isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 6 : 8),
          _buildPoruthamCard('Mahendra', 'Positive alignment', true,
              isVerySmallScreen, isSmallScreen),
          SizedBox(height: isVerySmallScreen ? 6 : 8),
          _buildPoruthamCard('Yoni', 'Needs attention', false,
              isVerySmallScreen, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildPoruthamCard(String title, String description, bool isPositive,
      bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: isPositive
            ? AppTheme.successColor.withOpacity(0.1)
            : AppTheme.warningColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
        border: Border.all(
          color: isPositive
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.warningColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.check_circle : Icons.warning,
            color: isPositive ? AppTheme.successColor : AppTheme.warningColor,
            size: isVerySmallScreen ? 20 : 24,
          ),
          SizedBox(width: isVerySmallScreen ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 1 : 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 12 : 14,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalVerdict(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: AppTheme.successColor.withOpacity(0.1),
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
              children: [
                Icon(
                  Icons.wb_sunny,
                  color: const Color(0xFF2D3748),
                  size: isVerySmallScreen ? 20 : 24,
                ),
                SizedBox(width: isVerySmallScreen ? 6 : 8),
                Text(
                  'Final Verdict',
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
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 6 : 8),
            Text(
              'Marriage Compatibility Assessment',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Text(
              '82/100',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 36 : 48,
                fontWeight: FontWeight.bold,
                color: AppTheme.successColor,
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 6 : 8),
            Text(
              'This is an excellent match with strong compatibility in most aspects. The couple shows great potential for a harmonious and successful marriage.',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: const Color(0xFF374151),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildVerdictScore(
                    '27/36', 'Ashtakoota', isVerySmallScreen, isSmallScreen),
                _buildVerdictScore(
                    '8/10', 'Nakshatra', isVerySmallScreen, isSmallScreen),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isVerySmallScreen ? 8 : 12,
                    vertical: isVerySmallScreen ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: isVerySmallScreen ? 3 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      StarRating(
                          rating: 4.5, size: isVerySmallScreen ? 14 : 16),
                      SizedBox(height: isVerySmallScreen ? 1 : 2),
                      Text(
                        'Rating',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 8 : 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerdictScore(
      String score, String label, bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 8 : 12,
        vertical: isVerySmallScreen ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: isVerySmallScreen ? 3 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            score,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 12 : 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 1 : 2),
          Text(
            label,
            style: TextStyle(
              fontSize: isVerySmallScreen ? 8 : 10,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 16 : 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(
                Icons.bookmark_border,
                color: Colors.white,
                size: isVerySmallScreen ? 18 : 20,
              ),
              label: Text(
                'Save to History',
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 13
                          : 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    EdgeInsets.symmetric(vertical: isVerySmallScreen ? 12 : 16),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                ),
              ),
            ),
          ),
          SizedBox(width: isVerySmallScreen ? 12 : 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(
                Icons.download,
                color: Colors.white,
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
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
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
}
