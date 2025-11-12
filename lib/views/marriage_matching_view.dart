import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Import models
import '../models/marriage_matching_models.dart';
import '../utils/navigation_utils.dart';

// Import providers
import '../providers/marriage_matching_provider.dart';

// Import services
import '../services/astrology_service.dart';
import '../services/profile_service.dart';
import '../services/storage_service.dart';

// Import widgets
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

// Import theme
import '../theme/app_theme.dart';

// Import config
import '../config/constants.dart';

class MarriageMatchingView extends StatefulWidget {
  const MarriageMatchingView({super.key});

  @override
  State<MarriageMatchingView> createState() => _MarriageMatchingViewState();
}

class _MarriageMatchingViewState extends State<MarriageMatchingView>
    with TickerProviderStateMixin {
  late AnimationController _headerAnimationController;
  late AnimationController _cardAnimationController;
  late AnimationController _compatibilityAnimationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardAnimation;
  late Animation<double> _compatibilityAnimation;

  // Real data state
  MarriageMatchResponse? _marriageMatch;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _compatibilityAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _headerAnimation = CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeInOut,
    );

    _cardAnimation = CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeOutBack,
    );

    _compatibilityAnimation = CurvedAnimation(
      parent: _compatibilityAnimationController,
      curve: Curves.easeInOut,
    );

    // Start animations
    Future.delayed(const Duration(milliseconds: 100), () {
      _headerAnimationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _cardAnimationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      _compatibilityAnimationController.forward();
    });

    // Load real marriage compatibility data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMarriageCompatibility();
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _cardAnimationController.dispose();
    _compatibilityAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadMarriageCompatibility() async {
    setState(() => _isLoading = true);

    try {
      // Resolve a valid main profile id
      String? mainProfileId;

      // 1) Try cached profile
      final cachedProfile = await StorageService.getUserProfileData();
      if (cachedProfile != null) {
        final candidate =
            (cachedProfile['id'] ?? cachedProfile['profile_id'])?.toString();
        if (candidate != null && candidate.isNotEmpty) {
          mainProfileId = candidate;
        }
      }

      // 2) If not cached, fetch profiles and pick first
      if (mainProfileId == null) {
        final profiles = await ProfileService.getProfiles();
        if (profiles.isNotEmpty) {
          mainProfileId = profiles.first.id;
          // Cache for downstream consumers
          try {
            await StorageService.saveUserProfileData(profiles.first.toJson());
          } catch (_) {}
        }
      }

      if (mainProfileId == null || mainProfileId.isEmpty) {
        throw Exception(
            'No profile available. Create a profile to run matching.');
      }

      // Partner data (could be collected from UI in future)
      final partnerData = ProfileCreateRequest(
        name: 'Sample Partner',
        birthDate: '1995-03-15',
        birthTime: '10:30:00',
        birthPlace: 'Mumbai, India',
        gender: 'female',
      );

      // Call backend with valid IDs
      final marriageMatch = await AstrologyService.analyzeMarriageCompatibility(
        mainProfileId,
        partnerData,
      );

      setState(() {
        _marriageMatch = marriageMatch;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading marriage compatibility: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;
    final horizontalPadding =
        isSmallScreen ? (isVerySmallScreen ? 12.0 : 16.0) : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildProfilesSection(horizontalPadding),
            const SizedBox(height: 24),
            _buildCompatibilitySection(horizontalPadding),
            const SizedBox(height: 24),
            _buildCompatibilityCharts(horizontalPadding),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 20.0 : 24.0;
    final containerSize = isVerySmallScreen ? 40.0 : 48.0;
    final titleSize = isVerySmallScreen ? 20.0 : 24.0;

    return AnimatedBuilder(
      animation: _headerAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -50 * (1 - _headerAnimation.value)),
          child: Opacity(
            opacity: _headerAnimation.value,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFFF8E1),
              ),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: SafeArea(
                child: Row(
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Consistent back navigation control
                    GestureDetector(
                      onTap: () => NavigationUtils.goBackOrDashboard(context),
                      child: Container(
                        width: containerSize,
                        height: containerSize,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCD34D).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: const Color(0xFF2D3748),
                          size: iconSize,
                        ),
                      ),
                    ),
                    Text(
                      'Marriage Matching',
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    Container(
                      width: containerSize,
                      height: containerSize,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCD34D).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.bookmark_outline,
                        color: const Color(0xFF2D3748),
                        size: iconSize,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfilesSection(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final avatarSize = isVerySmallScreen ? 64.0 : 80.0;
    final nameSize = isVerySmallScreen ? 14.0 : 18.0;
    final genderSize = isVerySmallScreen ? 12.0 : 14.0;
    final detailsSize = isVerySmallScreen ? 10.0 : 12.0;

    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimation.value,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: [
                Expanded(
                  child: _buildProfileCard(
                    'https://images.unsplash.com/photo-1494790108755-2616b612b05b?w=150',
                    'Priya Sharma',
                    'Female',
                    'DOB: 15 Mar 1995\nTime: 10:30 AM\nPlace: Mumbai\nNakshatra: Bharani',
                    avatarSize,
                    nameSize,
                    genderSize,
                    detailsSize,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildProfileCard(
                    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
                    'Arjun Patel',
                    'Male',
                    'DOB: 22 Aug 1993\nTime: 07:15 PM\nPlace: Ahmedabad\nNakshatra: Rohini',
                    avatarSize,
                    nameSize,
                    genderSize,
                    detailsSize,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(
      String imageUrl,
      String name,
      String gender,
      String details,
      double avatarSize,
      double nameSize,
      double genderSize,
      double detailsSize) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              gradient: gender == 'Female'
                  ? const LinearGradient(
                      colors: [Color(0xFFEC4899), Color(0xFFF472B6)])
                  : const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)]),
              borderRadius: BorderRadius.circular(avatarSize / 2),
              border: Border.all(
                color: gender == 'Female'
                    ? const Color(0xFFEC4899)
                    : const Color(0xFF3B82F6),
                width: 3,
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular((avatarSize - 6) / 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular((avatarSize - 6) / 2),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.person, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(
              fontSize: nameSize,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            gender,
            style: TextStyle(
              fontSize: genderSize,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            details,
            style: TextStyle(
              fontSize: detailsSize,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilitySection(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final heartIconSize = isVerySmallScreen ? 32.0 : 40.0;
    final heartContainerSize = isVerySmallScreen ? 64.0 : 80.0;
    final titleSize = isVerySmallScreen ? 16.0 : 20.0;
    final scoreSize = isVerySmallScreen ? 20.0 : 24.0;
    final subtitleSize = isVerySmallScreen ? 12.0 : 16.0;
    final detailSize = isVerySmallScreen ? 10.0 : 12.0;

    return AnimatedBuilder(
      animation: _compatibilityAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _compatibilityAnimation.value)),
          child: Opacity(
            opacity: _compatibilityAnimation.value,
            child: Column(
              children: [
                Container(
                  width: heartContainerSize,
                  height: heartContainerSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCD34D),
                    borderRadius: BorderRadius.circular(heartContainerSize / 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFCD34D).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: heartIconSize,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFCD34D),
                        Color(0xFFF59E0B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFCD34D).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Compatibility Score',
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  _marriageMatch != null
                                      ? '${(_marriageMatch!.compatibilityScore * 36 / 100).toInt()}'
                                      : 'Loading...',
                                  style: TextStyle(
                                    fontSize: scoreSize,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '/36',
                                  style: TextStyle(
                                    fontSize: subtitleSize,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: isVerySmallScreen ? 16 : 20,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Overall Marriage Matching',
                        style: TextStyle(
                          fontSize: subtitleSize,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Progress bar
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFEF4444),
                              Color(0xFFF59E0B),
                              Color(0xFF10B981),
                            ],
                          ),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _marriageMatch != null
                              ? (_marriageMatch!.compatibilityScore / 100.0)
                              : 0.75,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildCompatibilityDetail(
                              'Score',
                              _marriageMatch != null
                                  ? '${(_marriageMatch!.compatibilityScore * 36 / 100).toInt()}/36'
                                  : 'Loading...',
                              detailSize),
                          _buildCompatibilityDetail(
                              'Match',
                              _marriageMatch?.overallMatch ?? 'Loading...',
                              detailSize),
                          _buildCompatibilityDetail(
                              'Method',
                              _marriageMatch?.astrologyCalculationMethod ??
                                  'Real API',
                              detailSize),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompatibilityDetail(
      String label, String value, double detailSize) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: detailSize,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: detailSize + 4,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityCharts(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final titleSize = isVerySmallScreen ? 16.0 : 20.0;
    final chartTitleSize = isVerySmallScreen ? 12.0 : 16.0;
    final iconSize = isVerySmallScreen ? 14.0 : 16.0;
    final buttonSize = isVerySmallScreen ? 10.0 : 14.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFEF3C7),
            Color(0xFFFCD34D),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFCD34D).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
                'Compatibility Charts',
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.compare_arrows,
                      color: Colors.white,
                      size: iconSize,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Compare',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: buttonSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                  children: [
                    Text(
                      "Priya's Chart",
                      style: TextStyle(
                        fontSize: chartTitleSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildChartNumber('12', const Color(0xFFEC4899)),
                        _buildChartNumber('1', const Color(0xFF3B82F6)),
                        _buildChartNumber('2', const Color(0xFF10B981)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "Arjun's Chart",
                      style: TextStyle(
                        fontSize: chartTitleSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildChartNumber('12', const Color(0xFFEC4899)),
                        _buildChartNumber('1', const Color(0xFF3B82F6)),
                        _buildChartNumber('2', const Color(0xFF10B981)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartNumber(String number, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
