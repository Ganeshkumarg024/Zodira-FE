import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/planetary_strength_model.dart';

class PlanetaryStrengthAnalysis extends StatefulWidget {
  final String profile;

  const PlanetaryStrengthAnalysis({super.key, required this.profile});

  @override
  State<PlanetaryStrengthAnalysis> createState() => _PlanetaryStrengthAnalysisState();
}

class _PlanetaryStrengthAnalysisState extends State<PlanetaryStrengthAnalysis> {
  late Future<PlanetaryStrengthData> _planetaryDataFuture;

  @override
  void initState() {
    super.initState();
    // addSamplePlanetaryData(widget.profile);
    if (widget.profile.isNotEmpty) {
      _planetaryDataFuture = _fetchPlanetaryStrengthData(widget.profile);
    }
  }

  @override
  void didUpdateWidget(covariant PlanetaryStrengthAnalysis oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile != widget.profile && widget.profile.isNotEmpty) {
      setState(() {
        _planetaryDataFuture = _fetchPlanetaryStrengthData(widget.profile);
      });
    }
  }



/*
  Future<void> addSamplePlanetaryData(String profileId) async {
    final data = {
      'overall_strength': 0.82,
      'overall_rating': 'Strong',
      'last_updated': DateTime.now().toIso8601String(),
      'planets': [
        {
          'planet': 'Sun',
          'natchathra': 'Sagittarius 25°',
          'strength': 0.85,
          'position': 'Sagittarius 25°'
        },
        {
          'planet': 'Moon',
          'natchathra': 'Cancer 12°',
          'strength': 0.92,
          'position': 'Cancer 12°'
        },
        {
          'planet': 'Mars',
          'natchathra': 'Capricorn 8°',
          'strength': 0.78,
          'position': 'Capricorn 8°'
        },
        {
          'planet': 'Mercury',
          'natchathra': 'Scorpio 18°',
          'strength': 0.65,
          'position': 'Scorpio 18°'
        },
        {
          'planet': 'Venus',
          'natchathra': 'Libra 3°',
          'strength': 0.88,
          'position': 'Libra 3°'
        }
      ],
    };

    await FirebaseFirestore.instance
        .collection('planetary_strength_analysis')
        .doc(profileId)
        .set(data);
  }
*/

  Future<PlanetaryStrengthData> _fetchPlanetaryStrengthData(String profileId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('planetary_strength_analysis')
          .doc(profileId)
          .get();

      if (doc.exists) {
        return PlanetaryStrengthData.fromMap(doc.data()!, profileId);
      } else {
        throw Exception('Planetary strength data not found for profile: $profileId');
      }
    } catch (e) {
      throw Exception('Failed to fetch planetary strength data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PlanetaryStrengthData>(
      future: _planetaryDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingState(context);
        } else if (snapshot.hasError) {
          return _buildErrorState(context, snapshot.error.toString());
        } else if (snapshot.hasData) {
          return _buildPlanetaryStrength(context, snapshot.data!);
        } else {
          return _buildErrorState(context, 'No data available');
        }
      },
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
          const SizedBox(height: 16),
          Text(
            'Unable to load planetary data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlanetaryStrength(BuildContext context, PlanetaryStrengthData data) {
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
            'Planetary Strength Analysis',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 20),
          ...data.planets.map((planet) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPlanetaryStrengthItem(
              planet.planet,
              planet.position,
              planet.strength,
              _getPlanetColor(planet.planet),
              context,
            ),
          )),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Planetary Strength',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 14 : 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Based on current positions',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(data.overallStrength * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                    Text(
                      data.overallRating,
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 10 : 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getPlanetColor(String planet) {
    switch (planet.toLowerCase()) {
      case 'sun':
        return const Color(0xFFFFA726);
      case 'moon':
        return const Color(0xFF3B82F6);
      case 'mars':
        return const Color(0xFFEF4444);
      case 'mercury':
        return const Color(0xFF10B981);
      case 'venus':
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF6C63FF);
    }
  }

  Widget _buildPlanetaryStrengthItem(
      String planet, String position, double strength, Color color, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Row(
      children: [
        Container(
          width: isVerySmallScreen ? 28 : 32,
          height: isVerySmallScreen ? 28 : 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              planet[0],
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: isVerySmallScreen ? 12 : 14,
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
                planet,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                  fontSize: isVerySmallScreen ? 12 : 14,
                ),
              ),
              Text(
                position,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 10 : 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(strength * 100).toInt()}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: isVerySmallScreen ? 12 : 14,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: isVerySmallScreen ? 50 : 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: strength,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}