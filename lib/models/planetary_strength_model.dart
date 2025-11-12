class PlanetaryStrengthData {
  final String profileId;
  final double overallStrength;
  final String overallRating;
  final List<PlanetData> planets;
  final DateTime lastUpdated;

  PlanetaryStrengthData({
    required this.profileId,
    required this.overallStrength,
    required this.overallRating,
    required this.planets,
    required this.lastUpdated,
  });

  factory PlanetaryStrengthData.fromMap(Map<String, dynamic> data, String profileId) {
    return PlanetaryStrengthData(
      profileId: profileId,
      overallStrength: (data['overall_strength'] as num).toDouble(),
      overallRating: data['overall_rating'] as String,
      planets: (data['planets'] as List).map((planet) => PlanetData.fromMap(planet)).toList(),
      lastUpdated: DateTime.parse(data['last_updated'] as String),
    );
  }
}

class PlanetData {
  final String planet;
  final String natchathra;
  final String position;
  final double strength;

  PlanetData({
    required this.planet,
    required this.natchathra,
    required this.position,
    required this.strength,
  });

  factory PlanetData.fromMap(Map<String, dynamic> data) {
    return PlanetData(
      planet: data['planet'] as String,
      natchathra: data['natchathra'] as String,
      position: data['position'] as String,
      strength: (data['strength'] as num).toDouble(),
    );
  }
}