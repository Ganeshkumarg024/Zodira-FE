class DashboardData {
  final List<DashboardProfile> profiles;
  final List<dynamic> recentPredictions;
  final List<dynamic> recentMarriageMatches;
  final DashboardSummary summary;

  DashboardData({
    required this.profiles,
    required this.recentPredictions,
    required this.recentMarriageMatches,
    required this.summary,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      profiles: json['profiles'] != null
          ? (json['profiles'] as List)
              .map((p) => DashboardProfile.fromJson(p))
              .toList()
          : [],
      recentPredictions: json['recent_predictions'] ?? [],
      recentMarriageMatches: json['recent_marriage_matches'] ?? [],
      summary: DashboardSummary.fromJson(json['summary'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profiles': profiles.map((p) => p.toJson()).toList(),
      'recent_predictions': recentPredictions,
      'recent_marriage_matches': recentMarriageMatches,
      'summary': summary.toJson(),
    };
  }
}

// ✅ NEW: Enhanced Dashboard Profile with Real Astrology Data
class EnhancedDashboardProfile {
  final String id;
  final String name;
  final String birthDate;
  final String birthTime;
  final String birthPlace;
  final String gender;

  // ✅ NEW: Real astrology calculations
  final String? zodiacSign;
  final String? moonSign;
  final String? nakshatra;
  final String? ascendant;
  final String? varna;
  final String? guna;
  final String? element;
  final String? modality;

  // ✅ NEW: Technical metadata
  final String? astrologyCalculationMethod;
  final String? astrologyCalculatedAt;
  final Map<String, dynamic>? planetaryPositions;
  final Map<String, dynamic>? houses;

  final String? profileImage;
  final bool hasChart;
  final bool hasPredictions;
  final int predictionCount;
  final int marriageMatchCount;

  EnhancedDashboardProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.gender,
    this.zodiacSign,
    this.moonSign,
    this.nakshatra,
    this.ascendant,
    this.varna,
    this.guna,
    this.element,
    this.modality,
    this.astrologyCalculationMethod,
    this.astrologyCalculatedAt,
    this.planetaryPositions,
    this.houses,
    this.profileImage,
    this.hasChart = false,
    this.hasPredictions = false,
    this.predictionCount = 0,
    this.marriageMatchCount = 0,
  });

  factory EnhancedDashboardProfile.fromJson(Map<String, dynamic> json) {
    return EnhancedDashboardProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      birthDate: json['birth_date'] ?? json['birthDate'] ?? '',
      birthTime: json['birth_time'] ?? json['birthTime'] ?? '',
      birthPlace: json['birth_place'] ?? json['birthPlace'] ?? '',
      gender: json['gender'] ?? '',
      zodiacSign: json['zodiac_sign'],
      moonSign: json['moon_sign'],
      nakshatra: json['nakshatra'],
      ascendant: json['ascendant'],
      varna: json['varna'],
      guna: json['guna'],
      element: json['element'],
      modality: json['modality'],
      astrologyCalculationMethod: json['astrology_calculation_method'],
      astrologyCalculatedAt: json['astrology_calculated_at'],
      planetaryPositions: json['planetary_positions'],
      houses: json['houses'],
      profileImage: json['profile_image'],
      hasChart: json['has_chart'] ?? false,
      hasPredictions: json['has_predictions'] ?? false,
      predictionCount: json['prediction_count'] ?? 0,
      marriageMatchCount: json['marriage_match_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birth_date': birthDate,
      'birth_time': birthTime,
      'birth_place': birthPlace,
      'gender': gender,
      'zodiac_sign': zodiacSign,
      'moon_sign': moonSign,
      'nakshatra': nakshatra,
      'ascendant': ascendant,
      'varna': varna,
      'guna': guna,
      'element': element,
      'modality': modality,
      'astrology_calculation_method': astrologyCalculationMethod,
      'astrology_calculated_at': astrologyCalculatedAt,
      'planetary_positions': planetaryPositions,
      'houses': houses,
      'profile_image': profileImage,
      'has_chart': hasChart,
      'has_predictions': hasPredictions,
      'prediction_count': predictionCount,
      'marriage_match_count': marriageMatchCount,
    };
  }

  String get zodiacEmoji {
    switch (zodiacSign?.toLowerCase()) {
      case 'aries':
        return '♈';
      case 'taurus':
        return '♉';
      case 'gemini':
        return '♊';
      case 'cancer':
        return '♋';
      case 'leo':
        return '♌';
      case 'virgo':
        return '♍';
      case 'libra':
        return '♎';
      case 'scorpio':
        return '♏';
      case 'sagittarius':
        return '♐';
      case 'capricorn':
        return '♑';
      case 'aquarius':
        return '♒';
      case 'pisces':
        return '♓';
      default:
        return '⭐';
    }
  }

  // ✅ NEW: Real astrology data validation
  bool get hasRealAstrologyData =>
      zodiacSign != null &&
      moonSign != null &&
      nakshatra != null &&
      ascendant != null;

  String get calculationStatus {
    if (astrologyCalculationMethod != null) {
      return '✅ $astrologyCalculationMethod';
    }
    return '⏳ Calculating...';
  }
}

class DashboardProfile {
  final String id;
  final String name;
  final String zodiacSign;
  final String? profileImage;
  final bool hasChart;
  final bool hasPredictions;
  final int predictionCount;
  final int marriageMatchCount;

  DashboardProfile({
    required this.id,
    required this.name,
    required this.zodiacSign,
    this.profileImage,
    this.hasChart = false,
    this.hasPredictions = false,
    this.predictionCount = 0,
    this.marriageMatchCount = 0,
  });

  factory DashboardProfile.fromJson(Map<String, dynamic> json) {
    return DashboardProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      zodiacSign: json['zodiac_sign'] ?? '',
      profileImage: json['profile_image'],
      hasChart: json['has_chart'] ?? false,
      hasPredictions: json['has_predictions'] ?? false,
      predictionCount: json['prediction_count'] ?? 0,
      marriageMatchCount: json['marriage_match_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'zodiac_sign': zodiacSign,
      'profile_image': profileImage,
      'has_chart': hasChart,
      'has_predictions': hasPredictions,
      'prediction_count': predictionCount,
      'marriage_match_count': marriageMatchCount,
    };
  }

  String get zodiacEmoji {
    switch (zodiacSign.toLowerCase()) {
      case 'aries':
        return '♈';
      case 'taurus':
        return '♉';
      case 'gemini':
        return '♊';
      case 'cancer':
        return '♋';
      case 'leo':
        return '♌';
      case 'virgo':
        return '♍';
      case 'libra':
        return '♎';
      case 'scorpio':
        return '♏';
      case 'sagittarius':
        return '♐';
      case 'capricorn':
        return '♑';
      case 'aquarius':
        return '♒';
      case 'pisces':
        return '♓';
      default:
        return '⭐';
    }
  }
}

class DashboardSummary {
  final int totalProfiles;
  final int totalPredictions;
  final int totalMarriageMatches;
  final String todayFortune;
  final double averageCompatibility;

  DashboardSummary({
    this.totalProfiles = 0,
    this.totalPredictions = 0,
    this.totalMarriageMatches = 0,
    this.todayFortune = '',
    this.averageCompatibility = 0.0,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalProfiles: json['total_profiles'] ?? 0,
      totalPredictions: json['total_predictions'] ?? 0,
      totalMarriageMatches: json['total_marriage_matches'] ?? 0,
      todayFortune: json['today_fortune'] ?? '',
      averageCompatibility: (json['average_compatibility'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_profiles': totalProfiles,
      'total_predictions': totalPredictions,
      'total_marriage_matches': totalMarriageMatches,
      'today_fortune': todayFortune,
      'average_compatibility': averageCompatibility,
    };
  }
}
