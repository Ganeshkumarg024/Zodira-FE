import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';

class MantraStotraView extends StatefulWidget {
  const MantraStotraView({super.key});

  @override
  State<MantraStotraView> createState() => _MantraStotraViewState();
}

class _MantraStotraViewState extends State<MantraStotraView>
    with TickerProviderStateMixin {
  int _selectedTab = 0; // 0: General Mantras, 1: Personalized
  String _selectedCategory = 'All';
  late AnimationController _headerAnimationController;
  late AnimationController _cardAnimationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardAnimation;

  final List<String> categories = [
    'All',
    'Health',
    'Wealth',
    'Peace',
    'Love',
    'Education'
  ];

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

    _headerAnimation = CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeInOut,
    );

    _cardAnimation = CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeOutBack,
    );

    // Start animations
    Future.delayed(const Duration(milliseconds: 100), () {
      _headerAnimationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _cardAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _cardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;
    final horizontalPadding =
        isSmallScreen ? (isVerySmallScreen ? 12.0 : 16.0) : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildTabSection(horizontalPadding),
            const SizedBox(height: 20),
            _buildSearchBar(horizontalPadding),
            const SizedBox(height: 20),
            _buildCategoryChips(horizontalPadding),
            const SizedBox(height: 24),
            _buildTodaysMantra(horizontalPadding),
            const SizedBox(height: 24),
            _buildPopularMantras(horizontalPadding),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 18.0 : 20.0;
    final containerSize = isVerySmallScreen ? 28.0 : 32.0;
    final titleSize = isVerySmallScreen ? 14.0 : 16.0;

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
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
                      'Mantra & Stotra',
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
                        Icons.notifications_outlined,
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

  Widget _buildTabSection(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 16.0 : 20.0;
    final textSize = isVerySmallScreen ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = 0;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? const Color(0xFFFCD34D)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: const Color(0xFFFCD34D),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: _selectedTab == 0
                          ? Colors.white
                          : const Color(0xFFFCD34D),
                      size: iconSize,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'General Mantras',
                      style: TextStyle(
                        fontSize: textSize,
                        fontWeight: FontWeight.w600,
                        color: _selectedTab == 0
                            ? Colors.white
                            : const Color(0xFFFCD34D),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = 1;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? const Color(0xFFFCD34D)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: const Color(0xFFFCD34D),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person,
                      color: _selectedTab == 1
                          ? Colors.white
                          : const Color(0xFFFCD34D),
                      size: iconSize,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Personalized',
                      style: TextStyle(
                        fontSize: textSize,
                        fontWeight: FontWeight.w600,
                        color: _selectedTab == 1
                            ? Colors.white
                            : const Color(0xFFFCD34D),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 20.0 : 24.0;
    final hintSize = isVerySmallScreen ? 14.0 : 16.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: const Color(0xFFFCD34D),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: const Color(0xFFFCD34D),
              size: iconSize,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search mantras...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF9CA3AF),
                    fontSize: hintSize,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final chipSize = isVerySmallScreen ? 12.0 : 14.0;

    return Container(
      height: 40,
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFCD34D) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFFCD34D),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: chipSize,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFFFCD34D),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTodaysMantra(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final omSize = isVerySmallScreen ? 20.0 : 24.0;
    final containerSize = isVerySmallScreen ? 48.0 : 56.0;
    final titleSize = isVerySmallScreen ? 16.0 : 20.0;
    final subtitleSize = isVerySmallScreen ? 12.0 : 14.0;
    final mantraSize = isVerySmallScreen ? 24.0 : 28.0;
    final descriptionSize = isVerySmallScreen ? 14.0 : 16.0;
    final buttonSize = isVerySmallScreen ? 12.0 : 16.0;

    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimation.value,
          child: Container(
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
              border: Border.all(
                color: const Color(0xFFFCD34D),
                width: 2,
              ),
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
                  children: [
                    Container(
                      width: containerSize,
                      height: containerSize,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(containerSize / 2),
                      ),
                      child: Center(
                        child: Text(
                          'ॐ',
                          style: TextStyle(
                            fontSize: omSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Mantra",
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Based on your Nakshatra',
                            style: TextStyle(
                              fontSize: subtitleSize,
                              color: const Color(0xFF4A5568),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'ॐ नमः शिवाय',
                  style: TextStyle(
                    fontSize: mantraSize,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Om Namah Shivaya - For strength, peace and removing obstacles',
                  style: TextStyle(
                    fontSize: descriptionSize,
                    color: const Color(0xFF4A5568),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          _showMantraPlayer();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_arrow, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Play',
                              style: TextStyle(
                                fontSize: buttonSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          _showAlarmDialog();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.alarm, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Set Alarm',
                              style: TextStyle(
                                fontSize: buttonSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopularMantras(double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final titleSize = isVerySmallScreen ? 18.0 : 20.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Mantras',
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          _buildMantraCard(
            'गणपति मंत्र',
            'Ganpati Mantra',
            'For removing obstacles and new beginnings',
            'ॐ गं गणपतये नमः',
            const Color(0xFFEC4899),
            Icons.auto_awesome,
            horizontalPadding,
          ),
          const SizedBox(height: 16),
          _buildMantraCard(
            'महामृत्युंजय मंत्र',
            'Mahamrityunjaya Mantra',
            'For health, healing and protection',
            'ॐ त्र्यम्बकं यजामहे...',
            const Color(0xFF10B981),
            Icons.healing,
            horizontalPadding,
          ),
          const SizedBox(height: 16),
          _buildMantraCard(
            'लक्ष्मी मंत्र',
            'Lakshmi Mantra',
            'For wealth and prosperity',
            'ॐ श्रीं महालक्ष्म्यै नमः',
            const Color(0xFFF59E0B),
            Icons.monetization_on,
            horizontalPadding,
          ),
        ],
      ),
    );
  }

  Widget _buildMantraCard(
      String hindiTitle,
      String englishTitle,
      String description,
      String mantra,
      Color color,
      IconData icon,
      double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 24.0 : 28.0;
    final containerSize = isVerySmallScreen ? 48.0 : 56.0;
    final titleSize = isVerySmallScreen ? 14.0 : 18.0;
    final subtitleSize = isVerySmallScreen ? 12.0 : 14.0;
    final mantraSize = isVerySmallScreen ? 14.0 : 16.0;
    final heartSize = isVerySmallScreen ? 18.0 : 20.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: containerSize,
            height: containerSize,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(
              icon,
              color: color,
              size: iconSize,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hindiTitle,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  englishTitle,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: Colors.grey.shade600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mantra,
                  style: TextStyle(
                    fontSize: mantraSize,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.favorite_outline,
              color: color,
              size: heartSize,
            ),
          ),
        ],
      ),
    );
  }

  void _showMantraPlayer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 300,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Playing Mantra',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFCD34D),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(
                Icons.pause,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'ॐ नमः शिवाय',
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 12),
            Slider(
              value: 0.3,
              onChanged: (value) {},
              activeColor: const Color(0xFFFCD34D),
              inactiveColor: Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }

  void _showAlarmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Set Mantra Alarm',
          style: TextStyle(
            fontSize: 18.0,
          ),
        ),
        content: Text(
          'Choose a time for your daily mantra reminder',
          style: TextStyle(
            fontSize: 14.0,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mantra alarm set for 6:00 AM daily'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCD34D),
            ),
            child:
                const Text('Set Alarm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
