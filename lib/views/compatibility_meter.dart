import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/compatibility_meter_model.dart';

class CompatibilityMeter extends StatefulWidget {
  final String profile;

  const CompatibilityMeter({super.key, required this.profile});

  @override
  State<CompatibilityMeter> createState() => _CompatibilityMeterState();
}

class _CompatibilityMeterState extends State<CompatibilityMeter> {
  late Future<CompatibilityMeterData> _compatibilityDataFuture;

  @override
  void initState() {
    super.initState();
    // addSampleCompatibilityData(widget.profile);
    if (widget.profile.isNotEmpty) {
      _compatibilityDataFuture = _fetchCompatibilityData(widget.profile);
    }
  }
  @override
  void didUpdateWidget(covariant CompatibilityMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile != widget.profile && widget.profile.isNotEmpty) {
      setState(() {
        _compatibilityDataFuture = _fetchCompatibilityData(widget.profile);
      });
    }
  }


/*
  Future<void> addSampleCompatibilityData(String profileId) async {
    final data = {
      'overall_match': 0.82,
      'emotional_score': 0.85,
      'mental_score': 0.72,
      'physical_score': 0.91,
      'last_updated': DateTime.now().toIso8601String(),
    };

    await FirebaseFirestore.instance
        .collection('compatibility_meter')
        .doc(profileId)
        .set(data);
  }
*/

  Future<CompatibilityMeterData> _fetchCompatibilityData(String profileId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('compatibility_meter')
          .doc(profileId)
          .get();

      if (doc.exists) {
        return CompatibilityMeterData.fromMap(doc.data()!, profileId);
      } else {
        throw Exception('Compatibility data not found for profile: $profileId');
      }
    } catch (e) {
      throw Exception('Failed to fetch compatibility data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CompatibilityMeterData>(
      future: _compatibilityDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingState(context);
        } else if (snapshot.hasError) {
          return _buildErrorState(context, snapshot.error.toString());
        } else if (snapshot.hasData) {
          return _buildCompatibilityMeter(context, snapshot.data!);
        } else {
          return _buildErrorState(context, 'No data available');
        }
      },
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Compatibility Meter',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: CircularProgressIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Compatibility Meter',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade400),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to load compatibility data: $error',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityMeter(BuildContext context, CompatibilityMeterData data) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final cardPadding = isVerySmallScreen ? 16.0 : 24.0;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Compatibility Meter',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: isVerySmallScreen ? 200 : 250,
                  height: isVerySmallScreen ? 100 : 125,
                  child: CustomPaint(
                    painter: SemiCircularGaugePainter(
                      progress: data.overallMatch,
                      progressColor: const Color(0xFF5AB66F),
                      backgroundColor: Colors.grey.shade200,
                    ),
                  ),
                ),
                Positioned(
                  bottom: isVerySmallScreen ? 20 : 25,
                  child: Column(
                    children: [
                      Text(
                        '${(data.overallMatch * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 28 : 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      Text(
                        'Overall Match',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 12 : 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Text(
                    '0',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isVerySmallScreen ? 10 : 12,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Text(
                    '100',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isVerySmallScreen ? 10 : 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: data.scores.map((score) =>
                _buildCompatibilityScore(score.score, score.label, score.color, context)
            ).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompatibilityScore(String score, String label, Color color, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Column(
      children: [
        Text(
          score,
          style: TextStyle(
            fontSize: isVerySmallScreen ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: isVerySmallScreen ? 10 : 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

// Keep your existing SemiCircularGaugePainter class as it is
class SemiCircularGaugePainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;

  SemiCircularGaugePainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    // Background arc (semi-circle)
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159, // Start from left (π radians)
      3.14159, // Sweep half circle (π radians)
      false,
      backgroundPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159, // Start from left
      3.14159 * progress, // Sweep based on progress
      false,
      progressPaint,
    );

    // Draw scale marks
    final scalePaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    // Draw 0 and 100 marks
    for (int i = 0; i <= 100; i += 20) {
      final angle = 3.14159 + (3.14159 * (i / 100));
      final startPoint = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      final endPoint = Offset(
        center.dx + (radius - 8) * cos(angle),
        center.dy + (radius - 8) * sin(angle),
      );

      canvas.drawLine(startPoint, endPoint, scalePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}