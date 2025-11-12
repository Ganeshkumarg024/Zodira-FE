import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_dashboard/theme/app_theme.dart';

// Custom Card Widget
class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Container(
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
        border: Border.all(
          color: const Color(0xFFFCD34D),
        ),
      ),
      padding: padding,
      child: child,
    );
  }
}

// Custom Button Widget
enum ButtonVariant { primary, outline }

enum ButtonSize { small, medium, large }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = variant == ButtonVariant.primary;
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final isSmallScreen = screenWidth < 600;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isVerySmallScreen ? 12 : 16),
          decoration: BoxDecoration(
            gradient: isPrimary ? AppTheme.primaryGradient : null,
            color: isPrimary ? null : Colors.white,
            borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
            border: Border.all(
              color: isPrimary ? Colors.transparent : AppTheme.primaryColor,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: isPrimary ? Colors.white : AppTheme.secondaryColor,
                  size: isVerySmallScreen ? 16 : 20,
                ),
                SizedBox(width: isVerySmallScreen ? 6 : 8),
              ],
              Text(
                text,
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 14
                          : 16,
                  fontWeight: FontWeight.bold,
                  color: isPrimary ? Colors.white : AppTheme.secondaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PredictionsReportView extends StatefulWidget {
  const PredictionsReportView({super.key});

  @override
  State<PredictionsReportView> createState() => _PredictionsReportViewState();
}

class _PredictionsReportViewState extends State<PredictionsReportView>
    with TickerProviderStateMixin {
  int _activeTab = 0; // 0: Daily, 1: Weekly, 2: Monthly
  bool _isProfileDropdownVisible = false;
  bool _isShareModalVisible = false;

  // Animation controllers for various animations
  late AnimationController _headerAnimationController;
  late Animation<double> _headerAnimation;

  // Controllers for category expansion
  final Map<String, bool> _expandedCategories = {
    'general': false,
    'career': false,
    'health': false,
    'relationships': false,
    'spiritual': false,
  };

  @override
  void initState() {
    super.initState();

    // Initialize header animation
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerAnimation = CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeInOut,
    );

    // Start animation after a small delay
    Future.delayed(const Duration(milliseconds: 100), () {
      _headerAnimationController.forward();
    });

    // Auto-expand first category after a delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        _expandedCategories['general'] = true;
      });
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }

  void _toggleCategory(String category) {
    setState(() {
      _expandedCategories[category] = !_expandedCategories[category]!;
    });

    // Add a small vibration or haptic feedback
    // In a real app, you would use HapticFeedback.lightImpact()
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Header section
                _buildHeader(isVerySmallScreen, isSmallScreen),

                // Tab Navigation
                _buildTabNavigation(isVerySmallScreen, isSmallScreen),

                // Profile Selector
                _buildProfileSelector(isVerySmallScreen, isSmallScreen),

                // Content based on active tab
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _activeTab == 0
                      ? _buildDailyContent(isVerySmallScreen, isSmallScreen)
                      : _activeTab == 1
                          ? _buildWeeklyContent(
                              isVerySmallScreen, isSmallScreen)
                          : _buildMonthlyContent(),
                ),

                // Action Buttons
                _buildActionButtons(isVerySmallScreen, isSmallScreen),

                SizedBox(height: isVerySmallScreen ? 16 : 20),
              ],
            ),
          ),

          // Share Modal
          if (_isShareModalVisible)
            _buildShareModal(isVerySmallScreen, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isVerySmallScreen, bool isSmallScreen) {
    return FadeTransition(
      opacity: _headerAnimation,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          isVerySmallScreen ? 16 : 24,
          isVerySmallScreen ? 12 : 16,
          isVerySmallScreen ? 16 : 24,
          isVerySmallScreen ? 12 : 16,
        ),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: isVerySmallScreen ? 8 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: isVerySmallScreen ? 36 : 40,
                height: isVerySmallScreen ? 36 : 40,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 18 : 20),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: isVerySmallScreen ? 18 : 20,
                ),
              ),
            ),
            Text(
              'Predictions',
              style: TextStyle(
                fontSize: isVerySmallScreen
                    ? 18
                    : isSmallScreen
                        ? 20
                        : 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 36 : 40), // Spacer for symmetry
          ],
        ),
      ),
    );
  }

  Widget _buildTabNavigation(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
      ),
      child: CustomCard(
        padding: EdgeInsets.all(isVerySmallScreen ? 2 : 4),
        child: Row(
          children: [
            _buildTabButton('Daily', 0, isVerySmallScreen, isSmallScreen),
            _buildTabButton('Weekly', 1, isVerySmallScreen, isSmallScreen),
            _buildTabButton('Monthly', 2, isVerySmallScreen, isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(
      String title, int index, bool isVerySmallScreen, bool isSmallScreen) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: isVerySmallScreen ? 8 : 12),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient : null,
            color: isActive ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isVerySmallScreen
                    ? 12
                    : isSmallScreen
                        ? 13
                        : 14,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : AppTheme.secondaryColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSelector(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isVerySmallScreen ? 16 : 24,
        0,
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
      ),
      child: CustomCard(
        padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Profile',
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 16
                        : isSmallScreen
                            ? 18
                            : 20,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isProfileDropdownVisible = !_isProfileDropdownVisible;
                    });
                  },
                  child: Container(
                    width: isVerySmallScreen ? 28 : 32,
                    height: isVerySmallScreen ? 28 : 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius:
                          BorderRadius.circular(isVerySmallScreen ? 14 : 16),
                    ),
                    child: Icon(
                      _isProfileDropdownVisible
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: Colors.white,
                      size: isVerySmallScreen ? 18 : 20,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isVerySmallScreen ? 8 : 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 20 : 24),
                  child: Image.network(
                    'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-3.jpg',
                    width: isVerySmallScreen ? 40 : 48,
                    height: isVerySmallScreen ? 40 : 48,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: isVerySmallScreen ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rajesh Kumar',
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 14
                              : isSmallScreen
                                  ? 16
                                  : 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 2 : 4),
                      Text(
                        '15 Mar 1993 • Chennai',
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 10
                              : isSmallScreen
                                  ? 12
                                  : 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 1 : 2),
                      Text(
                        'Bharani Nakshatra',
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 10
                              : isSmallScreen
                                  ? 12
                                  : 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: isVerySmallScreen ? 28 : 32,
                  height: isVerySmallScreen ? 28 : 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius:
                        BorderRadius.circular(isVerySmallScreen ? 6 : 8),
                  ),
                  child: Icon(
                    Icons.pie_chart,
                    color: Colors.white,
                    size: isVerySmallScreen ? 14 : 16,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: _isProfileDropdownVisible
                  ? Column(
                      children: [
                        const SizedBox(height: 12),
                        _buildProfileOption(
                          'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-1.jpg',
                          'Priya Sharma',
                          '22 Aug 1995 • Mumbai',
                          isVerySmallScreen,
                          isSmallScreen,
                        ),
                        const SizedBox(height: 8),
                        _buildProfileOption(
                          'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-4.jpg',
                          'Arjun Patel',
                          '10 Dec 1990 • Delhi',
                          isVerySmallScreen,
                          isSmallScreen,
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(String imageUrl, String name, String details,
      bool isVerySmallScreen, bool isSmallScreen) {
    return GestureDetector(
      onTap: () {
        // In a real app, this would switch the profile
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile switched to $name'),
            backgroundColor: AppTheme.secondaryColor,
          ),
        );
        setState(() {
          _isProfileDropdownVisible = false;
        });
      },
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 8 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.5),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(isVerySmallScreen ? 16 : 20),
              child: Image.network(
                imageUrl,
                width: isVerySmallScreen ? 32 : 40,
                height: isVerySmallScreen ? 32 : 40,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 8 : 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 12
                        : isSmallScreen
                            ? 13
                            : 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 2 : 4),
                Text(
                  details,
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 10
                        : isSmallScreen
                            ? 12
                            : 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyContent(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          // Date Header
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: isVerySmallScreen ? 8 : 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
            child: Stack(
              children: [
                Positioned(
                  right: isVerySmallScreen ? -24 : -32,
                  top: isVerySmallScreen ? -24 : -32,
                  child: CircleAvatar(
                    radius: isVerySmallScreen ? 30 : 40,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Positioned(
                  right: isVerySmallScreen ? -12 : -16,
                  top: isVerySmallScreen ? -12 : -16,
                  child: CircleAvatar(
                    radius: isVerySmallScreen ? 18 : 24,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Today\'s Predictions',
                          style: TextStyle(
                            fontSize: isVerySmallScreen
                                ? 18
                                : isSmallScreen
                                    ? 20
                                    : 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 2 : 4),
                        Text(
                          'Tuesday, 17 September 2024',
                          style: TextStyle(
                            fontSize: isVerySmallScreen
                                ? 12
                                : isSmallScreen
                                    ? 13
                                    : 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: isVerySmallScreen ? 48 : 64,
                      height: isVerySmallScreen ? 48 : 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.wb_sunny,
                        color: Colors.white,
                        size: isVerySmallScreen ? 24 : 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),

          // Prediction Categories
          _buildPredictionCategory(
            'General Life',
            'Overall mood & daily focus',
            '✨',
            FontAwesomeIcons.solidStar,
            AppTheme.primaryColor,
            'general',
            'Today your energy will be exceptionally high, favoring personal growth and new beginnings. The planetary alignments suggest a day of optimism and clarity in decision-making.',
            isVerySmallScreen,
            isSmallScreen,
            energyLevel: 'High ⚡',
            luckFactor: '85%',
          ),

          const SizedBox(height: 16),

          _buildPredictionCategory(
            'Career & Finance',
            'Opportunities & caution',
            '💼',
            FontAwesomeIcons.briefcase,
            AppTheme.primaryColor,
            'career',
            'Professional opportunities are highlighted today. A significant career development or financial gain is possible. However, avoid making impulsive investment decisions.',
            isVerySmallScreen,
            isSmallScreen,
            opportunities: 'New projects, promotions',
            caution: 'Avoid risky investments',
          ),

          const SizedBox(height: 16),

          _buildPredictionCategory(
            'Health',
            'Energy level & wellness',
            '💚',
            FontAwesomeIcons.heart,
            AppTheme.primaryColor,
            'health',
            'Your vitality is strong today. Focus on maintaining balance between work and rest. Light exercise and meditation will enhance your well-being significantly.',
            isVerySmallScreen,
            isSmallScreen,
            vitality: 'Strong 💪',
            stressLevel: 'Low',
          ),

          const SizedBox(height: 16),

          _buildPredictionCategory(
            'Relationships',
            'Family, partner, friends',
            '❤️',
            FontAwesomeIcons.users,
            AppTheme.primaryColor,
            'relationships',
            'Harmony prevails in personal relationships. However, avoid conflicts and be patient with family members. Your romantic life shows positive developments.',
            isVerySmallScreen,
            isSmallScreen,
            family: 'Peaceful 🕊️',
            romance: 'Positive 💕',
            friends: 'Supportive 🤝',
          ),

          const SizedBox(height: 16),

          _buildPredictionCategory(
            'Spiritual Guidance',
            'Inner balance message',
            '🧘',
            FontAwesomeIcons.om,
            AppTheme.primaryColor,
            'spiritual',
            'Today is perfect for spiritual practices and self-reflection. Meditation and prayer will bring inner peace and clarity. Trust your intuition in important decisions.',
            isVerySmallScreen,
            isSmallScreen,
            mantra: 'Om Gam Ganapataye Namaha',
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCategory(
    String title,
    String subtitle,
    String moodIcon,
    IconData icon,
    Color iconColor,
    String categoryKey,
    String description,
    bool isVerySmallScreen,
    bool isSmallScreen, {
    String? energyLevel,
    String? luckFactor,
    String? opportunities,
    String? caution,
    String? vitality,
    String? stressLevel,
    String? family,
    String? romance,
    String? friends,
    String? mantra,
  }) {
    final bool isExpanded = _expandedCategories[categoryKey] ?? false;

    return CustomCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _toggleCategory(categoryKey),
            child: Container(
              padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: isVerySmallScreen ? 40 : 48,
                        height: isVerySmallScreen ? 40 : 48,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius:
                              BorderRadius.circular(isVerySmallScreen ? 8 : 12),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: isVerySmallScreen ? 18 : 20,
                        ),
                      ),
                      SizedBox(width: isVerySmallScreen ? 8 : 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: isVerySmallScreen
                                  ? 14
                                  : isSmallScreen
                                      ? 16
                                      : 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: isVerySmallScreen
                                  ? 10
                                  : isSmallScreen
                                      ? 12
                                      : 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        moodIcon,
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 20 : 24,
                        ),
                      ),
                      SizedBox(width: isVerySmallScreen ? 6 : 8),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: AppTheme.textSecondary,
                        size: isVerySmallScreen ? 20 : 24,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.5),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: isVerySmallScreen ? 8 : 12),
                    if (energyLevel != null && luckFactor != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Energy Level: $energyLevel',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.secondaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Luck Factor: $luckFactor',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (opportunities != null && caution != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Opportunities',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    opportunities,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Caution',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    caution,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (vitality != null && stressLevel != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Vitality: $vitality',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Stress Level: $stressLevel',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (family != null &&
                        romance != null &&
                        friends != null) ...[
                      const SizedBox(height: 8),
                      _buildRelationshipItem('Family:', family),
                      const SizedBox(height: 4),
                      _buildRelationshipItem('Romance:', romance),
                      const SizedBox(height: 4),
                      _buildRelationshipItem('Friends:', friends),
                    ],
                    if (mantra != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.purple[200]!,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mantra of the Day',
                              style: AppTheme.bodyMedium.copyWith(
                                color: Colors.purple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mantra,
                              style: AppTheme.bodyMedium.copyWith(
                                color: Colors.purple,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRelationshipItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyContent(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isVerySmallScreen ? 16 : 24,
        0,
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
      ),
      child: Column(
        children: [
          // Week Header
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Stack(
              children: [
                const Positioned(
                  right: -32,
                  top: -32,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white24,
                  ),
                ),
                const Positioned(
                  right: -16,
                  top: -16,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Predictions',
                          style: AppTheme.headlineSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '17-23 September 2024',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_view_week,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Weekly Timeline
          CustomCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7-Day Overview',
                  style: AppTheme.titleMedium.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDayCard('Tue', '17', '✨', true, false),
                    _buildDayCard('Wed', '18', '💼', false, false),
                    _buildDayCard('Thu', '19', '🔥', false, true),
                    _buildDayCard('Fri', '20', '❤️', false, false),
                    _buildDayCard('Sat', '21', '⚠️', false, false,
                        isChallenging: true),
                    _buildDayCard('Sun', '22', '🧘', false, false),
                    _buildDayCard('Mon', '23', '💚', false, false),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Weekly Breakdown
          _buildWeeklyBreakdownItem(
            FontAwesomeIcons.chartLine,
            AppTheme.secondaryColor,
            'General Overview',
            'Week summary',
            'This week brings a mix of opportunities and challenges. The first half focuses on career advancement and financial gains, while the weekend requires patience in personal matters. Overall energy remains positive with spiritual growth highlighted.',
          ),

          const SizedBox(height: 16),

          _buildWeeklyBreakdownItem(
            FontAwesomeIcons.star,
            Colors.green,
            'Strongest Day',
            'Thursday, 19 September',
            'Thursday stands out as your most favorable day for career progress, important meetings, and financial decisions. Jupiter\'s influence brings wisdom and success in professional endeavors.',
            isSpecial: true,
          ),

          const SizedBox(height: 16),

          _buildWeeklyBreakdownItem(
            FontAwesomeIcons.exclamationTriangle,
            Colors.red,
            'Challenging Day',
            'Saturday, 21 September',
            'Saturday may bring emotional tension and misunderstandings in relationships. Avoid important decisions and practice patience. Focus on rest and self-care activities.',
            isSpecial: true,
            isWarning: true,
          ),

          const SizedBox(height: 16),

          _buildWeeklyBreakdownItem(
            FontAwesomeIcons.globe,
            Colors.purple,
            'Planetary Influence',
            'Key transits shaping the week',
            'Venus transiting through Libra brings harmony in relationships and enhances your social charm. This is an excellent time for partnerships, artistic pursuits, and beautifying your surroundings.',
            hasSubContent: true,
            subContentTitle: 'Venus in Libra',
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(
    String day,
    String date,
    String mood,
    bool isActive,
    bool isBestDay, {
    bool isChallenging = false,
  }) {
    Color backgroundColor;
    Color textColor;

    if (isActive) {
      backgroundColor = AppTheme.primaryColor;
      textColor = Colors.white;
    } else if (isBestDay) {
      backgroundColor = Colors.green[100]!;
      textColor = Colors.green[800]!;
    } else if (isChallenging) {
      backgroundColor = Colors.red[100]!;
      textColor = Colors.red[800]!;
    } else {
      backgroundColor = Colors.white;
      textColor = Colors.black;
    }

    return Container(
      width: 40,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive
              ? AppTheme.secondaryColor
              : isBestDay
                  ? Colors.green
                  : isChallenging
                      ? Colors.red
                      : const Color(0xFFFFFBEB),
        ),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: AppTheme.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            date,
            style: AppTheme.titleSmall.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            mood,
            style: AppTheme.bodySmall.copyWith(
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBreakdownItem(
    IconData icon,
    Color iconColor,
    String title,
    String subtitle,
    String description, {
    bool isSpecial = false,
    bool isWarning = false,
    bool hasSubContent = false,
    String? subContentTitle,
  }) {
    return CustomCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSpecial
                      ? Colors.white.withOpacity(0.2)
                      : iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSpecial ? Colors.white : iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.titleMedium.copyWith(
                      color: isSpecial ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.bodySmall.copyWith(
                      color: isSpecial
                          ? Colors.white.withOpacity(0.8)
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: AppTheme.bodyMedium.copyWith(
              color: isSpecial
                  ? Colors.white.withOpacity(0.9)
                  : AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          if (hasSubContent && subContentTitle != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.purple[200]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subContentTitle,
                    style: AppTheme.bodyMedium.copyWith(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthlyContent() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          // Month Header
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Stack(
              children: [
                const Positioned(
                  right: -32,
                  top: -32,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white24,
                  ),
                ),
                const Positioned(
                  right: -16,
                  top: -16,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly Predictions',
                          style: AppTheme.headlineSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'September 2024',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Monthly Overview
          CustomCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        FontAwesomeIcons.calendarCheck,
                        color: AppTheme.secondaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly Overview',
                          style: AppTheme.titleMedium.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'September highlights',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'September brings a transformative period with significant opportunities for growth in both personal and professional spheres. The month emphasizes balance, relationships, and long-term planning.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Key Dates
          CustomCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.purple[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        FontAwesomeIcons.star,
                        color: Colors.purple,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Key Dates',
                          style: AppTheme.titleMedium.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Important days this month',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildKeyDateItem(
                  '19',
                  'Career Breakthrough',
                  'Ideal for job interviews, promotions',
                  Colors.green,
                ),
                const SizedBox(height: 12),
                _buildKeyDateItem(
                  '25',
                  'Relationship Focus',
                  'Perfect for proposals, commitments',
                  Colors.pink,
                ),
                const SizedBox(height: 12),
                _buildKeyDateItem(
                  '30',
                  'Financial Planning',
                  'Review investments, make budget',
                  AppTheme.secondaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyDateItem(
    String date,
    String title,
    String description,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                date,
                style: AppTheme.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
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
                  title,
                  style: AppTheme.bodyMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: AppTheme.bodySmall.copyWith(
                    color: color.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isVerySmallScreen ? 16 : 24,
        0,
        isVerySmallScreen ? 16 : 24,
        isVerySmallScreen ? 12 : 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'Save Prediction',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Prediction saved successfully!'),
                    backgroundColor: AppTheme.secondaryColor,
                  ),
                );
              },
              variant: ButtonVariant.outline,
              size: ButtonSize.medium,
              icon: Icons.bookmark_border,
            ),
          ),
          SizedBox(width: isVerySmallScreen ? 12 : 16),
          Expanded(
            child: CustomButton(
              text: 'Share',
              onPressed: () {
                setState(() {
                  _isShareModalVisible = true;
                });
              },
              variant: ButtonVariant.primary,
              size: ButtonSize.medium,
              icon: Icons.share,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareModal(bool isVerySmallScreen, bool isSmallScreen) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width *
              (isVerySmallScreen ? 0.85 : 0.8),
          padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isVerySmallScreen ? 16 : 24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: isVerySmallScreen ? 48 : 64,
                height: isVerySmallScreen ? 48 : 64,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius:
                      BorderRadius.circular(isVerySmallScreen ? 16 : 20),
                ),
                child: Icon(
                  Icons.share,
                  color: AppTheme.secondaryColor,
                  size: isVerySmallScreen ? 24 : 32,
                ),
              ),
              SizedBox(height: isVerySmallScreen ? 12 : 16),
              Text(
                'Share Prediction',
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 18
                      : isSmallScreen
                          ? 20
                          : 24,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isVerySmallScreen ? 6 : 8),
              Text(
                'Choose how you\'d like to share your predictions',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 12
                      : isSmallScreen
                          ? 13
                          : 14,
                  color: AppTheme.textSecondary,
                ),
              ),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
              _buildShareOption(
                FontAwesomeIcons.whatsapp,
                Colors.green,
                'WhatsApp',
                'Share via WhatsApp',
                isVerySmallScreen,
                isSmallScreen,
              ),
              const SizedBox(height: 12),
              _buildShareOption(
                FontAwesomeIcons.filePdf,
                Colors.red,
                'Download PDF',
                'Save as PDF document',
                isVerySmallScreen,
                isSmallScreen,
              ),
              const SizedBox(height: 12),
              _buildShareOption(
                FontAwesomeIcons.envelope,
                Colors.blue,
                'Email',
                'Send via email',
                isVerySmallScreen,
                isSmallScreen,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isShareModalVisible = false;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Cancel',
                    style: AppTheme.bodyMedium.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareOption(
    IconData icon,
    Color color,
    String title,
    String subtitle,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isShareModalVisible = false;
        });

        // Show a snackbar to confirm the action
        String message;
        if (title == 'Download PDF') {
          message = '${_getActiveTabName()} Prediction PDF Generated!';
        } else {
          message = '${_getActiveTabName()} Prediction Shared via $title!';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: color,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: isVerySmallScreen ? 40 : 48,
              height: isVerySmallScreen ? 40 : 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(isVerySmallScreen ? 8 : 12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: isVerySmallScreen ? 20 : 24,
              ),
            ),
            SizedBox(width: isVerySmallScreen ? 12 : 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 14
                        : isSmallScreen
                            ? 16
                            : 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isVerySmallScreen
                        ? 10
                        : isSmallScreen
                            ? 12
                            : 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getActiveTabName() {
    switch (_activeTab) {
      case 0:
        return 'Daily';
      case 1:
        return 'Weekly';
      case 2:
        return 'Monthly';
      default:
        return 'Prediction';
    }
  }
}
