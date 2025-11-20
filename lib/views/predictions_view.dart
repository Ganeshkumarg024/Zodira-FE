import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import models
import '../models/prediction_models.dart';
import '../models/user_profile.dart';

// Import providers
import '../providers/predictions_provider.dart';

// Import widgets
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

// Import theme
import '../theme/app_theme.dart';

// Import config
import '../config/constants.dart';
import '../utils/navigation_utils.dart';

class PredictionsView extends StatefulWidget {
  final dynamic profile;
  const PredictionsView({super.key, this.profile});

  @override
  State<PredictionsView> createState() => _PredictionsViewState();
}

class _PredictionsViewState extends State<PredictionsView>
    with TickerProviderStateMixin {
  int _activeTab = 0; // 0: Daily, 1: Weekly, 2: Monthly
  bool _isProfileDropdownVisible = false;
  bool _isShareModalVisible = false;
  bool _isBookmarked = false;

  // Profile selection state
  String _selectedProfileName = 'Rajesh Kumar';
  String _selectedProfileImage =
      'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-3.jpg';
  String _selectedProfileDetails = '15 Mar 1993 • Chennai';
  String _selectedProfileNakshatra = 'Bharani Nakshatra';

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Predictions data from Firebase
  Map<String, dynamic> _predictionsData = {};
  bool _isLoadingFirebaseData = true;
  String _errorMessage = '';

  // Animation controllers
  late AnimationController _headerAnimationController;
  late Animation<double> _headerAnimation;

  // Controllers for category expansion
  final Map<String, bool> _expandedCategories = {
    'general': false,
    'career': false,
    'health': false,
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

    // Load predictions from Firebase
    _fetchPredictionsData();

    // Auto-expand first category after a delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _expandedCategories['general'] = true;
        });
      }
    });

    // Load predictions from provider (if needed)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PredictionsProvider>().loadPredictions();
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }

  // Function to upload initial predictions data (call this once)
  Future<void> _uploadInitialPredictionsData() async {
    try {
      final predictionsData = {
        'daily_predictions': {
          'date': 'Tuesday, 17 September 2024',
          'categories': [
            {
              'key': 'general',
              'title': 'General Life',
              'subtitle': 'Overall day outlook',
              'mood_icon': '✨',
              'description': 'Today brings positive energy and new opportunities. Your ruling planet is in a favorable position, making it an excellent day for starting new projects and making important decisions.',
              'energy_level': 'High',
              'luck_factor': '8/10',
            },
            {
              'key': 'career',
              'title': 'Career & Finance',
              'subtitle': 'Professional growth',
              'mood_icon': '💼',
              'description': 'Expect positive developments in your career. A new opportunity may present itself. Financial gains are indicated through hard work and strategic planning.',
              'energy_level': 'Medium',
              'luck_factor': '7/10',
            },
            {
              'key': 'health',
              'title': 'Health & Wellness',
              'subtitle': 'Physical and mental wellbeing',
              'mood_icon': '💚',
              'description': 'Focus on maintaining balance. Pay attention to stress levels and ensure adequate rest. Light exercise and meditation will be beneficial.',
              'energy_level': 'Medium',
              'luck_factor': '6/10',
            },
            {
              'key': 'spiritual',
              'title': 'Spiritual Guidance',
              'subtitle': 'Inner peace and growth',
              'mood_icon': '🧘',
              'description': 'A good day for spiritual practices and self-reflection. Connect with your inner self through meditation or quiet contemplation.',
              'energy_level': 'High',
              'luck_factor': '9/10',
            },
          ],
        },
        'weekly_predictions': {
          'period': '17-23 September 2024',
          'overview': 'This week brings opportunities and challenges. Focus on career advancement and maintain balance in relationships. Mid-week is particularly favorable for financial decisions.',
          'key_events': [
            'Monday: New beginnings',
            'Wednesday: Financial opportunities',
            'Friday: Social connections',
            'Sunday: Rest and reflection'
          ],
        },
        'monthly_predictions': {
          'period': 'September 2024',
          'overview': 'September brings transformative opportunities. Focus on long-term planning and relationship building. The second half of the month is particularly favorable for career growth and personal development.',
          'key_themes': [
            'Career advancement',
            'Financial planning',
            'Relationship building',
            'Personal growth'
          ],
        },
        'last_updated': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('predictions')
          .doc("04f93182-636c-4d33-b9fb-c13e07e3b62f")
          .set(predictionsData);

      print('Initial predictions data uploaded successfully!');
      _fetchPredictionsData(); // Refresh data after upload
    } catch (e) {
      print('Error uploading initial predictions data: $e');
    }
  }

  // Function to fetch predictions data from Firebase
  Future<void> _fetchPredictionsData() async {
    final profileId = "${widget.profile}";
    try {
      setState(() {
        _isLoadingFirebaseData = true;
        _errorMessage = '';
      });

      final doc = await _firestore
          .collection('predictions')
          .doc(profileId)
          .get();

      print("pred view id---${widget.profile}");
      if (doc.exists && doc.data() != null) {
        setState(() {
          _predictionsData = doc.data()!;
          _isLoadingFirebaseData = false;
        });
      } else {
        setState(() {
          _isLoadingFirebaseData = false;
          _errorMessage = 'No predictions data found';
        });
        print('No predictions data found in Firebase');
      }
    } catch (e) {
      setState(() {
        _isLoadingFirebaseData = false;
        _errorMessage = 'Failed to fetch predictions: $e';
      });
      print('Error fetching predictions data: $e');
    }
  }

  void _toggleCategory(String category) {
    setState(() {
      _expandedCategories[category] = !_expandedCategories[category]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;
    final horizontalPadding =
    isSmallScreen ? (isVerySmallScreen ? 12.0 : 16.0) : 24.0;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                _buildTabNavigation(),

                if (_isLoadingFirebaseData)
                  _buildLoadingState()
                else if (_errorMessage.isNotEmpty)
                  _buildErrorState()
                else
                  Consumer<PredictionsProvider>(
                    builder: (context, provider, child) {
                      if (provider.isLoading) {
                        return Center(
                          child: Padding(
                            padding:
                            EdgeInsets.all(isVerySmallScreen ? 16.0 : 32.0),
                            child: CircularProgressIndicator(
                              strokeWidth: isVerySmallScreen ? 2 : 4,
                            ),
                          ),
                        );
                      }

                      if (provider.error != null) {
                        return Center(
                          child: Padding(
                            padding:
                            EdgeInsets.all(isVerySmallScreen ? 16.0 : 32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: isVerySmallScreen ? 32 : 48,
                                  color: AppTheme.errorColor,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Failed to load predictions',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.errorColor,
                                    fontSize: isVerySmallScreen ? 14 : null,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  provider.error!,
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textSecondary,
                                    fontSize: isVerySmallScreen ? 12 : null,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                CustomButton(
                                  text: 'Retry',
                                  onPressed: () {
                                    context
                                        .read<PredictionsProvider>()
                                        .loadPredictions();
                                  },
                                  size: ButtonSize.small,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _activeTab == 0
                            ? _buildDailyContent(horizontalPadding)
                            : _activeTab == 1
                            ? _buildWeeklyContent(horizontalPadding)
                            : _buildMonthlyContent(horizontalPadding),
                      );
                    },
                  ),
                _buildActionButtons(horizontalPadding),
                SizedBox(height: isVerySmallScreen ? 12 : 20),

                // Debug button to upload initial data (remove in production)
                // if (_predictionsData.isEmpty) ...[
                //   Container(
                //     padding: EdgeInsets.all(horizontalPadding),
                //     child: ElevatedButton(
                //       onPressed: _uploadInitialPredictionsData,
                //       child: const Text('Upload Initial Predictions Data to Firebase'),
                //     ),
                //   ),
                // ],
              ],
            ),
          ),

          // Share Modal
          if (_isShareModalVisible) _buildShareModal(),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading predictions...',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: AppTheme.errorColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load predictions',
            style: AppTheme.titleMedium.copyWith(
              color: AppTheme.errorColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Retry',
            onPressed: _fetchPredictionsData,
            size: ButtonSize.small,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 20.0 : 24.0;
    final containerSize = isVerySmallScreen ? 40.0 : 48.0;

    return FadeTransition(
      opacity: _headerAnimation,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          boxShadow: [AppTheme.mediumShadow],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back button (consistent across subpages)
              SizedBox(
                width: containerSize,
                height: containerSize,
                child: IconButton(
                  tooltip: 'Back',
                  icon: Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white,
                    size: isVerySmallScreen ? 16 : 18,
                  ),
                  onPressed: () => NavigationUtils.goBackOrDashboard(context),
                ),
              ),

              // Title and subtitle
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Predictions',
                    style: AppTheme.titleLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Your Cosmic Insights',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),

              // Actions: Share + Bookmark
              Row(
                children: [
                  Container(
                    width: containerSize,
                    height: containerSize,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(containerSize / 2),
                    ),
                    child: IconButton(
                      tooltip: 'Share',
                      icon: Icon(Icons.share,
                          color: Colors.white, size: iconSize),
                      onPressed: () {
                        setState(() {
                          _isShareModalVisible = true;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: containerSize,
                    height: containerSize,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(containerSize / 2),
                    ),
                    child: IconButton(
                      tooltip: _isBookmarked ? 'Saved' : 'Save',
                      icon: Icon(
                        _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.white,
                        size: iconSize,
                      ),
                      onPressed: () {
                        setState(() {
                          _isBookmarked = !_isBookmarked;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_isBookmarked
                                ? 'Prediction saved'
                                : 'Prediction unsaved'),
                            backgroundColor: AppTheme.primaryColor,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: CustomCard(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            _buildTabButton('Daily', 0),
            _buildTabButton('Weekly', 1),
            _buildTabButton('Monthly', 2),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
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
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient : null,
            color: isActive ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              title,
              style: AppTheme.labelLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : AppTheme.primaryColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDailyContent(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;
    final spacing = isVerySmallScreen ? 12.0 : 16.0;

    final dailyData = _predictionsData['daily_predictions'] as Map<String, dynamic>?;
    final categories = dailyData?['categories'] as List<dynamic>? ?? [];

    return Container(
      padding:
      EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, spacing),
      child: Column(
        children: [
          // Date Header
          CustomCard(
            gradient: AppTheme.primaryGradient,
            padding: EdgeInsets.all(cardPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today\'s Predictions',
                        style: AppTheme.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isVerySmallScreen ? 18 : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dailyData?['date'] ?? 'Tuesday, 17 September 2024',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: isVerySmallScreen ? 12 : null,
                        ),
                      ),
                    ],
                  ),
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
          ),
          SizedBox(height: spacing),

          // Prediction Categories from Firebase
          if (categories.isNotEmpty) ...[
            for (final category in categories)
              Column(
                children: [
                  _buildPredictionCategoryFromFirebase(
                    Map<String, dynamic>.from(category),
                  ),
                  SizedBox(height: spacing),
                ],
              ),
          ] else ...[
            // Fallback to default categories if no data
            _buildDefaultPredictionCategory(
                'General Life', '✨', FontAwesomeIcons.star, 'general'),
            SizedBox(height: spacing),
            _buildDefaultPredictionCategory(
                'Career & Finance', '💼', FontAwesomeIcons.briefcase, 'career'),
            SizedBox(height: spacing),
            _buildDefaultPredictionCategory(
                'Health', '💚', FontAwesomeIcons.heart, 'health'),
            SizedBox(height: spacing),
            _buildDefaultPredictionCategory(
                'Spiritual Guidance', '🧘', FontAwesomeIcons.om, 'spiritual'),
          ],
        ],
      ),
    );
  }

  Widget _buildPredictionCategoryFromFirebase(Map<String, dynamic> categoryData) {
    final String categoryKey = categoryData['key'] ?? 'general';
    final bool isExpanded = _expandedCategories[categoryKey] ?? false;

    return CustomCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _toggleCategory(categoryKey),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded( // <-- ADD THIS
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getIconForCategory(categoryKey),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded( // <-- ADD THIS so text wraps instead of overflowing
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                categoryData['title'] ?? 'Title',
                                style: AppTheme.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                categoryData['subtitle'] ?? 'Subtitle',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        categoryData['mood_icon'] ?? '✨',
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ],
              )
            ),
          ),
          if (isExpanded) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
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
                      categoryData['description'] ?? 'Description not available',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (categoryData['energy_level'] != null && categoryData['luck_factor'] != null) ...[
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Energy Level: ${categoryData['energy_level']}',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Luck Factor: ${categoryData['luck_factor']}',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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

  Widget _buildDefaultPredictionCategory(
      String title, String moodIcon, IconData icon, String categoryKey) {
    final bool isExpanded = _expandedCategories[categoryKey] ?? false;

    return CustomCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _toggleCategory(categoryKey),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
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
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Loading predictions...',
                            style: AppTheme.bodyMedium.copyWith(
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
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: AppTheme.textSecondary,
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
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.5),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: const Center(
                  child: Text('Prediction details will be loaded here'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeeklyContent(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;
    final spacing = isVerySmallScreen ? 12.0 : 16.0;

    final weeklyData = _predictionsData['weekly_predictions'] as Map<String, dynamic>?;

    return Container(
      padding:
      EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, spacing),
      child: Column(
        children: [
          // Week Header
          CustomCard(
            gradient: AppTheme.primaryGradient,
            padding: EdgeInsets.all(cardPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Predictions',
                        style: AppTheme.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isVerySmallScreen ? 18 : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weeklyData?['period'] ?? '17-23 September 2024',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: isVerySmallScreen ? 12 : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: isVerySmallScreen ? 48 : 64,
                  height: isVerySmallScreen ? 48 : 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_view_week,
                    color: Colors.white,
                    size: isVerySmallScreen ? 24 : 32,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: spacing),

          // Weekly Overview from Firebase
          CustomCard(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Overview',
                  style: AppTheme.titleLarge.copyWith(
                    fontSize: isVerySmallScreen ? 18 : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  weeklyData?['overview'] ?? 'This week brings opportunities and challenges. Focus on career advancement and maintain balance in relationships.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.5,
                    fontSize: isVerySmallScreen ? 14 : null,
                  ),
                ),
                const SizedBox(height: 16),
                if (weeklyData?['key_events'] != null) ...[
                  Text(
                    'Key Events:',
                    style: AppTheme.titleSmall.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (weeklyData!['key_events'] as List<dynamic>)
                        .map((event) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              event.toString(),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyContent(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;
    final spacing = isVerySmallScreen ? 12.0 : 16.0;

    final monthlyData = _predictionsData['monthly_predictions'] as Map<String, dynamic>?;

    return Container(
      padding:
      EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, spacing),
      child: Column(
        children: [
          // Month Header
          CustomCard(
            gradient: AppTheme.primaryGradient,
            padding: EdgeInsets.all(cardPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Predictions',
                        style: AppTheme.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isVerySmallScreen ? 18 : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthlyData?['period'] ?? 'September 2024',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: isVerySmallScreen ? 12 : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: isVerySmallScreen ? 48 : 64,
                  height: isVerySmallScreen ? 48 : 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_month,
                    color: Colors.white,
                    size: isVerySmallScreen ? 24 : 32,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: spacing),

          // Monthly Overview from Firebase
          CustomCard(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Overview',
                  style: AppTheme.titleLarge.copyWith(
                    fontSize: isVerySmallScreen ? 18 : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  monthlyData?['overview'] ?? 'September brings transformative opportunities. Focus on long-term planning and relationship building.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.5,
                    fontSize: isVerySmallScreen ? 14 : null,
                  ),
                ),
                const SizedBox(height: 16),
                if (monthlyData?['key_themes'] != null) ...[
                  Text(
                    'Key Themes:',
                    style: AppTheme.titleSmall.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (monthlyData!['key_themes'] as List<dynamic>)
                        .map((theme) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        theme.toString(),
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ... Keep all your existing methods (_buildActionButtons, _buildShareModal,
  // _buildShareOption, _getActiveTabName, _getIconForCategory, etc.)
  // These remain unchanged from your original code

  Widget _buildActionButtons(double horizontalPadding) {
    return Container(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Save Prediction',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Prediction saved successfully!'),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                    );
                  },
                  icon: Icons.bookmark_border,
                  variant: ButtonVariant.outline,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton(
                  text: 'Share',
                  onPressed: () {
                    setState(() {
                      _isShareModalVisible = true;
                    });
                  },
                  icon: Icons.share,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'View Birth Chart',
            onPressed: () {
              Navigator.pushNamed(context, '/rasi-chart');
            },
            icon: Icons.pie_chart,
            variant: ButtonVariant.outline,
          ),
        ],
      ),
    );
  }

  Widget _buildShareModal() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.share,
                  color: AppTheme.primaryColor,
                  size: 14,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Share Prediction',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose how you\'d like to share your predictions',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _buildShareOption(
                FontAwesomeIcons.whatsapp,
                Colors.green,
                'WhatsApp',
                'Share via WhatsApp',
              ),
              const SizedBox(height: 12),
              _buildShareOption(
                FontAwesomeIcons.filePdf,
                Colors.red,
                'Download PDF',
                'Save as PDF document',
              ),
              const SizedBox(height: 12),
              _buildShareOption(
                FontAwesomeIcons.envelope,
                Colors.blue,
                'Email',
                'Send via email',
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
                    style: AppTheme.labelLarge.copyWith(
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
      IconData icon, Color color, String title, String subtitle) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isShareModalVisible = false;
        });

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
        padding: const EdgeInsets.all(16),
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTheme.bodySmall.copyWith(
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

  IconData _getIconForCategory(String categoryKey) {
    switch (categoryKey) {
      case 'general':
        return FontAwesomeIcons.star;
      case 'career':
        return FontAwesomeIcons.briefcase;
      case 'health':
        return FontAwesomeIcons.heart;
      case 'spiritual':
        return FontAwesomeIcons.om;
      default:
        return FontAwesomeIcons.star;
    }
  }
}