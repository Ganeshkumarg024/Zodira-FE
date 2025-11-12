import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';

// Import config
import '../config/constants.dart';

class ServicesView extends StatefulWidget {
  const ServicesView({super.key});

  @override
  State<ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<ServicesView>
    with TickerProviderStateMixin {
  int _selectedCategory = 0;
  late AnimationController _headerAnimationController;
  late AnimationController _cardAnimationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardAnimation;

  final List<String> categories = [
    'All Services',
    'Predictions',
    'Analysis',
    'Matching',
    'Consultation'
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
    final horizontalPadding = isSmallScreen ? (isVerySmallScreen ? 8 : 12) : 16;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildCategoryTabs(),
            const SizedBox(height: 24),
            _buildFeaturedServices(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // Widget _buildHeader() {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //   final isVerySmallScreen = screenWidth < 360;
  //   final iconSize = isVerySmallScreen ? 20.0 : 24.0;
  //   final containerSize = isVerySmallScreen ? 40.0 : 48.0;
  //   final titleSize = isVerySmallScreen ? 14.0 : 16.0;
  //   final subtitleSize = isVerySmallScreen ? 12.0 : 14.0;

  //   return AnimatedBuilder(
  //     animation: _headerAnimation,
  //     builder: (context, child) {
  //       return Transform.translate(
  //         offset: Offset(0, -50 * (1 - _headerAnimation.value)),
  //         child: Opacity(
  //           opacity: _headerAnimation.value,
  //           child: Container(
  //             decoration: const BoxDecoration(
  //               gradient: LinearGradient(
  //                 begin: Alignment.topLeft,
  //                 end: Alignment.bottomRight,
  //                 colors: [
  //                   Color(0xFFFCD34D),
  //                   Color(0xFFF59E0B),
  //                 ],
  //               ),
  //             ),
  //             padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
  //             child: SafeArea(
  //               child: Column(
  //                 children: [
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       SizedBox(width: containerSize), // Spacer for symmetry
  //                       Text(
  //                         'Astrology Services',
  //                         style: TextStyle(
  //                           fontSize: titleSize,
  //                           fontWeight: FontWeight.bold,
  //                           color: Colors.white,
  //                         ),
  //                       ),
  //                       // Container(
  //                       //   width: containerSize,
  //                       //   height: containerSize,
  //                       //   decoration: BoxDecoration(
  //                       //     color: Colors.white.withOpacity(0.2),
  //                       //     borderRadius: BorderRadius.circular(20),
  //                       //   ),
  //                       //   child: Icon(
  //                       //     Icons.search,
  //                       //     color: Colors.white,
  //                       //     size: iconSize,
  //                       //   ),
  //                       // ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 16),
  //                   Text(
  //                     'Discover your cosmic destiny with our expert services',
  //                     textAlign: TextAlign.center,
  //                     style: TextStyle(
  //                       fontSize: subtitleSize,
  //                       color: Colors.white,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildHeader() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 18.0 : 20.0;
    final containerSize = isVerySmallScreen ? 28.0 : 32.0;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                // GestureDetector(
                //   onTap: () => Navigator.pushNamed(context, '/dashboard'),
                //   child: Container(
                //     width: containerSize,
                //     height: containerSize,
                //     decoration: BoxDecoration(
                //       color: Colors.white24,
                //       borderRadius: BorderRadius.circular(20),
                //     ),
                //     child: Icon(
                //       Icons.arrow_back,
                //       color: Colors.white,
                //       size: iconSize,
                //     ),
                //   ),
                // ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Astrology Services',
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isVerySmallScreen ? 18 : null,
                      ),
                    ),
                    Text(
                      'Discover your cosmic destiny',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: isVerySmallScreen ? 12 : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // GestureDetector(
            //   onTap: () {
            //     Navigator.pushNamed(context, '/create_profile');
            //   },
            //   child: Container(
            //     width: containerSize,
            //     height: containerSize,
            //     decoration: BoxDecoration(
            //       color: Colors.white24,
            //       borderRadius: BorderRadius.circular(20),
            //     ),
            //     child: Icon(
            //       FontAwesomeIcons.edit,
            //       color: Colors.white,
            //       size: iconSize,
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = 0;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                decoration: BoxDecoration(
                  color: _selectedCategory == 0
                      ? const Color(0xFFFCD34D)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: _selectedCategory == 0
                        ? const Color(0xFFFCD34D)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Center(
                  child: Text(
                    'All Services',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: _selectedCategory == 0
                          ? Colors.white
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = 1;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                decoration: BoxDecoration(
                  color: _selectedCategory == 1
                      ? const Color(0xFFFCD34D)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: _selectedCategory == 1
                        ? const Color(0xFFFCD34D)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Predictions',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: _selectedCategory == 1
                          ? Colors.white
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedServices() {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimation.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Featured Services',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildPremiumConsultationCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPremiumConsultationCard() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 24.0 : 28.0;
    final containerSize = isVerySmallScreen ? 28.0 : 32.0;
    final titleSize = isVerySmallScreen ? 12.0 : 14.0;
    final subtitleSize = isVerySmallScreen ? 10.0 : 12.0;
    final priceSize = isVerySmallScreen ? 18.0 : 20.0;
    final originalPriceSize = isVerySmallScreen ? 10.0 : 12.0;
    final buttonSize = isVerySmallScreen ? 10.0 : 12.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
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
              Row(
                children: [
                  Container(
                    width: containerSize,
                    height: containerSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: const Color(0xFFF59E0B),
                      size: iconSize,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Premium',
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      Text(
                        'Consultation',
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '1-on-1 with',
                        style: TextStyle(
                          fontSize: subtitleSize,
                          color: const Color(0xFF4A5568),
                        ),
                      ),
                      Text(
                        'Master Astrologer',
                        style: TextStyle(
                          fontSize: subtitleSize,
                          color: const Color(0xFF4A5568),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Premium',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isVerySmallScreen ? 10 : 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Get personalized guidance from our most experienced astrologers with 20+ years of expertise in Vedic astrology.',
            style: TextStyle(
              fontSize: subtitleSize,
              color: const Color(0xFF4A5568),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '₹599',
                        style: TextStyle(
                          fontSize: priceSize,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹999',
                        style: TextStyle(
                          fontSize: originalPriceSize,
                          color: Colors.grey.shade600,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '40% OFF',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isVerySmallScreen ? 10 : 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppConstants.walletRoute);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  'Book Now',
                  style: TextStyle(
                    fontSize: buttonSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
