import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/marriage_matching_models.dart';

class MarriageMatchingScreen extends StatefulWidget {
  const MarriageMatchingScreen({super.key});

  @override
  State<MarriageMatchingScreen> createState() => _MarriageMatchingScreenState();
}

class _MarriageMatchingScreenState extends State<MarriageMatchingScreen> {
  // Form controllers
  final TextEditingController _maleNameController = TextEditingController();
  final TextEditingController _maleDobController = TextEditingController();
  final TextEditingController _maleTimeController = TextEditingController();
  final TextEditingController _malePlaceController = TextEditingController();

  final TextEditingController _femaleNameController = TextEditingController();
  final TextEditingController _femaleDobController = TextEditingController();
  final TextEditingController _femaleTimeController = TextEditingController();
  final TextEditingController _femalePlaceController = TextEditingController();

  @override
  void dispose() {
    _maleNameController.dispose();
    _maleDobController.dispose();
    _maleTimeController.dispose();
    _malePlaceController.dispose();
    _femaleNameController.dispose();
    _femaleDobController.dispose();
    _femaleTimeController.dispose();
    _femalePlaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;
    final horizontalPadding =
        isSmallScreen ? (isVerySmallScreen ? 12.0 : 16.0) : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light off-white gray
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAppBar(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  _buildCosmicCompatibilityCard(),
                  SizedBox(height: screenHeight * 0.03),
                  _buildQuickActions(),
                  SizedBox(height: screenHeight * 0.03),
                  _buildRecentMatches(),
                  SizedBox(height: screenHeight * 0.03),
                  _buildNewCompatibilityCheck(),
                  SizedBox(height: screenHeight * 0.03),
                  _buildExpertConsultation(),
                  SizedBox(height: screenHeight * 0.03),
                  _buildSavedProfiles(),
                  SizedBox(height: screenHeight * 0.04),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD700), Color(0xFFFFC107)], // Warm yellow
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back arrow
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),

                // Title section
                const Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Marriage Matching',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Find Your Perfect Match',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                // Right icons
                // Row(
                //   children: [
                //     // Notifications
                //     GestureDetector(
                //       onTap: () => Navigator.pushNamed(context, '/notifications'),
                //       child: Container(
                //         width: 40,
                //         height: 40,
                //         decoration: BoxDecoration(
                //           color: Colors.white.withOpacity(0.2),
                //           borderRadius: BorderRadius.circular(20),
                //         ),
                //         child: const Icon(
                //           Icons.notifications_none,
                //           color: Colors.white,
                //           size: 20,
                //         ),
                //       ),
                //     ),
                //     const SizedBox(width: 8),
                //     // History
                //     GestureDetector(
                //       onTap: () => Navigator.pushNamed(context, '/history'),
                //       child: Container(
                //         width: 40,
                //         height: 40,
                //         decoration: BoxDecoration(
                //           color: Colors.white.withOpacity(0.2),
                //           borderRadius: BorderRadius.circular(20),
                //         ),
                //         child: const Icon(
                //           Icons.history,
                //           color: Colors.white,
                //           size: 20,
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCosmicCompatibilityCard() {
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Column(
        children: [
          // Heart icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite,
              color: Colors.pink,
              size: 24,
            ),
          ),
          const SizedBox(height: 16),

          // Title
          const Text(
            'Cosmic Compatibility',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Subtitle
          const Text(
            'Discover your marriage compatibility through ancient Vedic astrology',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Statistics
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                    '36', 'Total Gunas', const Color(0xFF10B981)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                    '18', 'Min Required', const Color(0xFF3B82F6)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('8', 'Aspects', const Color(0xFF8B5CF6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'New Match',
                'Start compatibility check',
                Icons.add_circle_outline,
                const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFFF8A50)],
                ),
                () => Navigator.pushNamed(context, '/new_match'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionButton(
                'Search Profile',
                'Find existing profiles',
                Icons.search,
                const LinearGradient(
                  colors: [Colors.white, Color(0xFFF3F4F6)],
                ),
                () => Navigator.pushNamed(context, '/search_profile'),
                isOutlined: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String title, String subtitle, IconData icon,
      Gradient gradient, VoidCallback onTap,
      {bool isOutlined = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: isOutlined ? Border.all(color: Colors.grey.shade300) : null,
          boxShadow: isOutlined
              ? null
              : [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: isOutlined ? Colors.grey.shade700 : Colors.white,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isOutlined ? Colors.grey.shade700 : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isOutlined ? Colors.grey.shade600 : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMatches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Matches',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/view_all_matches'),
              child: const Text(
                'View All',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildMatchCard(
            'Raj & Priya', 'Checked 2 days ago', 28, 'Excellent Match'),
        const SizedBox(height: 12),
        _buildMatchCard('Amit & Sneha', 'Checked 5 days ago', 22, 'Good Match'),
      ],
    );
  }

  Widget _buildMatchCard(
      String names, String date, int score, String matchType) {
    Color scoreColor;
    if (score > 24) {
      scoreColor = const Color(0xFF10B981); // Green
    } else if (score >= 18) {
      scoreColor = const Color(0xFFF59E0B); // Orange
    } else {
      scoreColor = const Color(0xFFEF4444); // Red
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Row(
                children: [
                  Icon(Icons.male, color: const Color(0xFF3B82F6), size: 20),
                  const SizedBox(width: 4),
                  Icon(Icons.female, color: const Color(0xFFEC4899), size: 20),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      names,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$score/36',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                  Text(
                    matchType,
                    style: TextStyle(
                      fontSize: 12,
                      color: scoreColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildAspectIndicator(
                  Icons.check_circle, 'Mental', const Color(0xFF10B981)),
              _buildAspectIndicator(
                  Icons.remove_circle, 'Physical', const Color(0xFFF59E0B)),
              _buildAspectIndicator(
                  Icons.cancel, 'Spiritual', const Color(0xFFEF4444)),
              _buildAspectIndicator(
                  Icons.check_circle, 'Financial', const Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/detailed_report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'View Detailed Report',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectIndicator(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildNewCompatibilityCheck() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'New Compatibility Check',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Enter birth details for matching',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildProfileForm(
                'Male Profile',
                Icons.male,
                _maleNameController,
                _maleDobController,
                _maleTimeController,
                _malePlaceController,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildProfileForm(
                'Female Profile',
                Icons.female,
                _femaleNameController,
                _femaleDobController,
                _femaleTimeController,
                _femalePlaceController,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileForm(
      String title,
      IconData icon,
      TextEditingController nameCtrl,
      TextEditingController dobCtrl,
      TextEditingController timeCtrl,
      TextEditingController placeCtrl) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppTheme.primaryColor, size: 20),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFormField(nameCtrl, 'Full Name', Icons.person),
          const SizedBox(height: 12),
          _buildFormField(dobCtrl, 'dd / mm / yyyy', Icons.calendar_today),
          const SizedBox(height: 12),
          _buildFormField(timeCtrl, 'hh : mm', Icons.access_time),
          const SizedBox(height: 12),
          _buildFormField(placeCtrl, 'Birth Place', Icons.location_on),
        ],
      ),
    );
  }

  Widget _buildFormField(
      TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 18),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildExpertConsultation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expert Consultation',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Get personalized advice from astrology experts',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildConsultationCard(
                'Video Call',
                Icons.videocam,
                '₹199/15min',
                const Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildConsultationCard(
                'Voice Call',
                Icons.phone,
                '₹99/15min',
                const Color(0xFF10B981),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/book_consultation'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Book Consultation Now',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConsultationCard(
      String title, IconData icon, String price, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedProfiles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Saved Profiles',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        _buildSavedProfileCard(
            'Rajesh Kumar', 'Male • Leo • 28 years', 'Mumbai, Maharashtra'),
        const SizedBox(height: 12),
        _buildSavedProfileCard(
            'Priya Sharma', 'Female • Pisces • 26 years', 'Delhi, India'),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade300,
              style: BorderStyle.solid,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/add_profile'),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: Color(0xFF6B7280)),
                SizedBox(width: 8),
                Text(
                  'Add New Profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavedProfileCard(String name, String details, String location) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.person,
              color: Color(0xFFFFA726),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/edit_profile'),
                icon:
                    const Icon(Icons.edit, color: Color(0xFF6B7280), size: 20),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.delete,
                    color: Color(0xFFEF4444), size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
