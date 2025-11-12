import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dart:async';
import 'dart:math' as math;
import 'auth_wrapper.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late AnimationController _starController;
  late Animation<double> _starAnimation;
  late AnimationController _loadingController;
  late Animation<double> _loadingAnimation;

  @override
  void initState() {
    super.initState();

    // Star rotation animation
    _starController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _starAnimation = Tween<double>(begin: 0, end: 360).animate(
      CurvedAnimation(parent: _starController, curve: Curves.linear),
    );

    // Loading bar animation
    _loadingController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );

    _loadingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeInOut),
    );

    // Start animations
    _loadingController.forward();

    // Check auth status
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Ensure splash shows for ~5 seconds minimum before continuing
    await Future.wait([
      authProvider.checkAuthStatus(),
      Future.delayed(const Duration(seconds: 5)),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFCD34D), // yellow-400
              Color(0xFFFDE68A), // yellow-300
              Color(0xFFFDE68A), // yellow-500
            ],
          ),
        ),
        child: Stack(
          children: [
            // Sparkle dots
            _buildSparkleDots(),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Rotating star
                  _buildRotatingStar(),

                  const SizedBox(height: 32),

                  // App title
                  const Text(
                    'Zodira',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937), // Dark gray instead of white
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Unlock Your Cosmic Destiny',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color:
                          Color(0xFF374151), // Darker gray instead of white70
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Bouncing dots
                  _buildBouncingDots(),

                  const SizedBox(height: 32),

                  // Loading text
                  const Text(
                    'LOADING YOUR STARS...',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151), // Dark gray instead of white70
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Loading bar
                  _buildLoadingBar(),
                ],
              ),
            ),

            // Bottom text
            const Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.dark_mode, size: 16, color: Color(0xFF374151)),
                    SizedBox(width: 8),
                    Text(
                      'Astrology • Predictions • Matching',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color:
                            Color(0xFF374151), // Dark gray instead of white70
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.star, size: 16, color: Color(0xFF374151)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSparkleDots() {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            top: 40,
            left: 40,
            child: _buildAnimatedSparkle(0),
          ),
          Positioned(
            top: 80,
            right: 64,
            child: _buildAnimatedSparkle(0.5),
          ),
          Positioned(
            top: 128,
            left: 80,
            child: _buildAnimatedSparkle(1.0),
          ),
          Positioned(
            bottom: 128,
            right: 40,
            child: _buildAnimatedSparkle(1.5),
          ),
          Positioned(
            bottom: 80,
            left: 64,
            child: _buildAnimatedSparkle(2.0),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 2,
            right: 32,
            child: _buildAnimatedSparkle(0.3),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 3,
            left: 32,
            child: _buildAnimatedSparkle(0.8),
          ),
          Positioned(
            bottom: MediaQuery.of(context).size.height / 3,
            right: 80,
            child: _buildAnimatedSparkle(1.3),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedSparkle(double delay) {
    return AnimatedBuilder(
      animation: _starController,
      builder: (context, child) {
        return Opacity(
          opacity: (delay % 2 == 0) ? 0.0 : 1.0,
          child: Container(
            width: (delay % 2 == 0) ? 8 : 4,
            height: (delay % 2 == 0) ? 8 : 4,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildRotatingStar() {
    return AnimatedBuilder(
      animation: _starAnimation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _starAnimation.value * 0.0174533, // Convert degrees to radians
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer rotating ring
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 4,
                  ),
                ),
              ),

              // Main star container
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.star,
                    size: 56,
                    color: Color(0xFFFCD34D),
                  ),
                ),
              ),

              // Small sparkle badge
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFCD34D),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBouncingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBouncingDot(0),
        const SizedBox(width: 8),
        _buildBouncingDot(0.2),
        const SizedBox(width: 8),
        _buildBouncingDot(0.4),
      ],
    );
  }

  Widget _buildBouncingDot(double delay) {
    return AnimatedBuilder(
      animation: _starController,
      builder: (context, child) {
        // Create bouncing effect with sine wave
        final bounceValue =
            0.5 + 0.5 * math.sin(_starController.value * 6.28 + delay);
        return Transform.translate(
          offset: Offset(0, -bounceValue * 10),
          child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingBar() {
    return AnimatedBuilder(
      animation: _loadingAnimation,
      builder: (context, child) {
        return Container(
          width: 192,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    width: constraints.maxWidth * _loadingAnimation.value,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
