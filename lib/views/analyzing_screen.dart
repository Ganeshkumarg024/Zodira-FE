import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/profile_provider.dart';
import '../providers/predictions_provider.dart';
import '../providers/marriage_matching_provider.dart';
import 'dashboard_view.dart';

class AnalyzingScreen extends StatefulWidget {
  @override
  _AnalyzingScreenState createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  Timer? _analysisTimer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _startAnalysis();
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.repeat();
  }

  void _startAnalysis() {
    // Force minimum 5 seconds analysis time
    _analysisTimer = Timer(Duration(seconds: 5), () async {
      await _completeAnalysis();
    });
  }

  Future<void> _completeAnalysis() async {
    if (!mounted) return;

    try {
      // Load all necessary data in parallel
      await _loadAllData();

      setState(() {
        _isLoading = false;
      });

      // Navigate to dashboard after a brief delay
      await Future.delayed(Duration(milliseconds: 500));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DashboardView()),
      );
    } catch (e) {
      print('Error during analysis: $e');
      // Even if there's an error, navigate to dashboard
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => DashboardView()),
        );
      }
    }
  }

  Future<void> _loadAllData() async {
    try {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      final predictionsProvider =
          Provider.of<PredictionsProvider>(context, listen: false);
      final marriageProvider =
          Provider.of<MarriageMatchingProvider>(context, listen: false);

      // Fetch all necessary data in parallel
      await Future.wait([
        profileProvider.getAllPersonProfiles(''), // Will use stored token
        predictionsProvider.loadPredictions(),
        _loadMarriageMatches(marriageProvider),
      ]);

      print('All dashboard data loaded successfully');
    } catch (e) {
      print('Error loading dashboard data: $e');
      // Continue even if some data fails to load
    }
  }

  Future<void> _loadMarriageMatches(
      MarriageMatchingProvider marriageProvider) async {
    try {
      // This will be implemented when we enhance the marriage provider
      print('Loading marriage matches...');
    } catch (e) {
      print('Error loading marriage matches: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _analysisTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade900, Colors.blue.shade900],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated cosmic icon
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _animationController.value * 2 * 3.14159,
                    child: Icon(
                      Icons.stars,
                      size: 100,
                      color: Colors.white,
                    ),
                  );
                },
              ),
              SizedBox(height: 30),

              Text(
                'Analyzing Your Cosmic Data',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 20),

              Text(
                'Generating personalized predictions\nand compatibility insights...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 40),

              // Progress indicator
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return Container(
                    width: 200,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _progressAnimation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue, Colors.purple],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 20),

              Text(
                '${(_progressAnimation.value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 40),

              // Loading animation
              if (_isLoading)
                SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),

              if (!_isLoading)
                Icon(
                  Icons.check_circle,
                  size: 50,
                  color: Colors.green,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
