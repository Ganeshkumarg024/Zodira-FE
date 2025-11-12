import 'dart:ui';

class CompatibilityMeterData {
  final String profileId;
  final double overallMatch;
  final double emotionalScore;
  final double mentalScore;
  final double physicalScore;
  final DateTime lastUpdated;

  CompatibilityMeterData({
    required this.profileId,
    required this.overallMatch,
    required this.emotionalScore,
    required this.mentalScore,
    required this.physicalScore,
    required this.lastUpdated,
  });

  factory CompatibilityMeterData.fromMap(Map<String, dynamic> data, String profileId) {
    return CompatibilityMeterData(
      profileId: profileId,
      overallMatch: (data['overall_match'] as num).toDouble(),
      emotionalScore: (data['emotional_score'] as num).toDouble(),
      mentalScore: (data['mental_score'] as num).toDouble(),
      physicalScore: (data['physical_score'] as num).toDouble(),
      lastUpdated: DateTime.parse(data['last_updated'] as String),
    );
  }

  // Helper method to get scores as list for easy iteration
  List<CompatibilityScore> get scores => [
    CompatibilityScore(
      score: '${(emotionalScore * 100).toInt()}%',
      label: 'Emotional',
      color: const Color(0xFF5AB66F),
    ),
    CompatibilityScore(
      score: '${(mentalScore * 100).toInt()}%',
      label: 'Mental',
      color: const Color(0xFF3B82F6),
    ),
    CompatibilityScore(
      score: '${(physicalScore * 100).toInt()}%',
      label: 'Physical',
      color: const Color(0xFF8B5CF6),
    ),
  ];
}

class CompatibilityScore {
  final String score;
  final String label;
  final Color color;

  CompatibilityScore({
    required this.score,
    required this.label,
    required this.color,
  });
}