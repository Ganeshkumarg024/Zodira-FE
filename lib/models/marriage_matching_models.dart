import 'package:flutter/material.dart';

/// Gender enum for person profiles
enum Gender {
  male,
  female,
}

/// Person profile for marriage matching
class MarriagePersonProfile {
  final String name;
  final DateTime? birthDate;
  final TimeOfDay? birthTime;
  final String? birthPlace;
  final Gender gender;
  final String? zodiacSign;
  final double? latitude;
  final double? longitude;
  final String? timezone;

  const MarriagePersonProfile({
    required this.name,
    this.birthDate,
    this.birthTime,
    this.birthPlace,
    required this.gender,
    this.zodiacSign,
    this.latitude,
    this.longitude,
    this.timezone,
  });

  /// Creates a copy of this MarriagePersonProfile with optional new values
  MarriagePersonProfile copyWith({
    String? name,
    DateTime? birthDate,
    TimeOfDay? birthTime,
    String? birthPlace,
    Gender? gender,
    String? zodiacSign,
    double? latitude,
    double? longitude,
    String? timezone,
  }) {
    return MarriagePersonProfile(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      birthTime: birthTime ?? this.birthTime,
      birthPlace: birthPlace ?? this.birthPlace,
      gender: gender ?? this.gender,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezone: timezone ?? this.timezone,
    );
  }

  /// Converts to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birthDate': birthDate?.toIso8601String(),
      'birthTime': birthTime != null
          ? '${birthTime!.hour.toString().padLeft(2, '0')}:${birthTime!.minute.toString().padLeft(2, '0')}'
          : null,
      'birthPlace': birthPlace,
      'gender': gender.name,
      'zodiacSign': zodiacSign,
      'latitude': latitude,
      'longitude': longitude,
      'timezone': timezone,
    };
  }

  /// Converts to groom/bride format for enhanced API
  Map<String, dynamic> toGroomBrideFormat() {
    return {
      'firstName': name.split(' ').first,
      'lastName': name.split(' ').length > 1
          ? name.split(' ').sublist(1).join(' ')
          : '',
      'birthDateTime': birthDate != null && birthTime != null
          ? DateTime(
              birthDate!.year,
              birthDate!.month,
              birthDate!.day,
              birthTime!.hour,
              birthTime!.minute,
            ).toUtc().toIso8601String()
          : null,
      'birthPlace': birthPlace ?? '',
      'timezone': timezone ?? 'UTC',
    };
  }

  /// Validates the profile data
  Map<String, String?> validate() {
    final errors = <String, String?>{};

    if (name.trim().isEmpty) {
      errors['name'] = 'Name is required';
    }

    if (birthDate == null) {
      errors['birthDate'] = 'Birth date is required';
    }

    if (birthTime == null) {
      errors['birthTime'] = 'Birth time is required';
    }

    if (birthPlace == null || birthPlace!.trim().isEmpty) {
      errors['birthPlace'] = 'Birth place is required';
    }

    if (latitude != null && (latitude! < -90 || latitude! > 90)) {
      errors['latitude'] = 'Latitude must be between -90 and 90';
    }

    if (longitude != null && (longitude! < -180 || longitude! > 180)) {
      errors['longitude'] = 'Longitude must be between -180 and 180';
    }

    return errors;
  }

  /// Checks if profile has minimum required data for API submission
  bool get hasMinimumData {
    return name.trim().isNotEmpty &&
        birthDate != null &&
        birthTime != null &&
        birthPlace != null &&
        birthPlace!.trim().isNotEmpty;
  }

  /// Creates from JSON response
  factory MarriagePersonProfile.fromJson(Map<String, dynamic> json) {
    TimeOfDay? birthTime;
    if (json['birthTime'] != null) {
      final timeParts = json['birthTime'].toString().split(':');
      birthTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
    }

    return MarriagePersonProfile(
      name: json['name'] ?? '',
      birthDate:
          json['birthDate'] != null ? DateTime.parse(json['birthDate']) : null,
      birthTime: birthTime,
      birthPlace: json['birthPlace'],
      gender: Gender.values.firstWhere((e) => e.name == json['gender'],
          orElse: () => Gender.male),
      zodiacSign: json['zodiacSign'],
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
      timezone: json['timezone']?.toString(),
    );
  }
}

/// Marriage match result
class MarriageMatch {
  final String? id;
  final MarriagePersonProfile maleProfile;
  final MarriagePersonProfile femaleProfile;
  final int totalGunas;
  final int minRequiredGunas;
  final double compatibilityPercentage;
  final String overallMatch;
  final Map<String, dynamic> gunaBreakdown;
  final Map<String, dynamic> doshaAnalysis;
  final List<String> recommendations;
  final int overallScore;
  final double mentalCompatibility;
  final double physicalCompatibility;
  final double emotionalCompatibility;
  final int varnaScore;
  final int vashyaScore;
  final int taraScore;
  final int yoniScore;
  final int grahaMaitriScore;
  final int ganaScore;
  final int bhakootScore;
  final int nadiScore;
  final bool hasManglikDosha;
  final DateTime? createdAt;

  const MarriageMatch({
    this.id,
    required this.maleProfile,
    required this.femaleProfile,
    required this.totalGunas,
    required this.minRequiredGunas,
    required this.compatibilityPercentage,
    required this.overallMatch,
    required this.gunaBreakdown,
    required this.doshaAnalysis,
    required this.recommendations,
    required this.overallScore,
    required this.mentalCompatibility,
    required this.physicalCompatibility,
    required this.emotionalCompatibility,
    required this.varnaScore,
    required this.vashyaScore,
    required this.taraScore,
    required this.yoniScore,
    required this.grahaMaitriScore,
    required this.ganaScore,
    required this.bhakootScore,
    required this.nadiScore,
    required this.hasManglikDosha,
    this.createdAt,
  });

  factory MarriageMatch.fromJson(Map<String, dynamic> json) {
    return MarriageMatch(
      id: json['id'],
    maleProfile: MarriagePersonProfile.fromJson(json['maleProfile'] ?? {}),
      femaleProfile:
          MarriagePersonProfile.fromJson(json['femaleProfile'] ?? {}),
      totalGunas: json['totalGunas'] ?? 0,
      minRequiredGunas: json['minRequiredGunas'] ?? 18,
      compatibilityPercentage: json['compatibilityPercentage'] ?? 0.0,
      overallMatch: json['overallMatch'] ?? '',
      gunaBreakdown: json['gunaBreakdown'] ?? {},
      doshaAnalysis: json['doshaAnalysis'] ?? {},
      recommendations: List<String>.from(json['recommendations'] ?? []),
      overallScore: json['overallScore'] ?? 0,
      mentalCompatibility: json['mentalCompatibility'] ?? 0.0,
      physicalCompatibility: json['physicalCompatibility'] ?? 0.0,
      emotionalCompatibility: json['emotionalCompatibility'] ?? 0.0,
      varnaScore: json['varnaScore'] ?? 0,
      vashyaScore: json['vashyaScore'] ?? 0,
      taraScore: json['taraScore'] ?? 0,
      yoniScore: json['yoniScore'] ?? 0,
      grahaMaitriScore: json['grahaMaitriScore'] ?? 0,
      ganaScore: json['ganaScore'] ?? 0,
      bhakootScore: json['bhakootScore'] ?? 0,
      nadiScore: json['nadiScore'] ?? 0,
      hasManglikDosha: json['hasManglikDosha'] ?? false,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  /// Converts to JSON for caching and storage
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'maleProfile': maleProfile.toJson(),
      'femaleProfile': femaleProfile.toJson(),
      'totalGunas': totalGunas,
      'minRequiredGunas': minRequiredGunas,
      'compatibilityPercentage': compatibilityPercentage,
      'overallMatch': overallMatch,
      'gunaBreakdown': gunaBreakdown,
      'doshaAnalysis': doshaAnalysis,
      'recommendations': recommendations,
      'overallScore': overallScore,
      'mentalCompatibility': mentalCompatibility,
      'physicalCompatibility': physicalCompatibility,
      'emotionalCompatibility': emotionalCompatibility,
      'varnaScore': varnaScore,
      'vashyaScore': vashyaScore,
      'taraScore': taraScore,
      'yoniScore': yoniScore,
      'grahaMaitriScore': grahaMaitriScore,
      'ganaScore': ganaScore,
      'bhakootScore': bhakootScore,
      'nadiScore': nadiScore,
      'hasManglikDosha': hasManglikDosha,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
  MarriageMatch copyWith({
    String? id,
    MarriagePersonProfile? maleProfile,
    MarriagePersonProfile? femaleProfile,
    int? totalGunas,
    int? minRequiredGunas,
    double? compatibilityPercentage,
    String? overallMatch,
    Map<String, dynamic>? gunaBreakdown,
    Map<String, dynamic>? doshaAnalysis,
    List<String>? recommendations,
    int? overallScore,
    double? mentalCompatibility,
    double? physicalCompatibility,
    double? emotionalCompatibility,
    int? varnaScore,
    int? vashyaScore,
    int? taraScore,
    int? yoniScore,
    int? grahaMaitriScore,
    int? ganaScore,
    int? bhakootScore,
    int? nadiScore,
    bool? hasManglikDosha,
    DateTime? createdAt,
  }) {
    return MarriageMatch(
      id: id ?? this.id,
      maleProfile: maleProfile ?? this.maleProfile,
      femaleProfile: femaleProfile ?? this.femaleProfile,
      totalGunas: totalGunas ?? this.totalGunas,
      minRequiredGunas: minRequiredGunas ?? this.minRequiredGunas,
      compatibilityPercentage: compatibilityPercentage ?? this.compatibilityPercentage,
      overallMatch: overallMatch ?? this.overallMatch,
      gunaBreakdown: gunaBreakdown ?? this.gunaBreakdown,
      doshaAnalysis: doshaAnalysis ?? this.doshaAnalysis,
      recommendations: recommendations ?? this.recommendations,
      overallScore: overallScore ?? this.overallScore,
      mentalCompatibility: mentalCompatibility ?? this.mentalCompatibility,
      physicalCompatibility: physicalCompatibility ?? this.physicalCompatibility,
      emotionalCompatibility: emotionalCompatibility ?? this.emotionalCompatibility,
      varnaScore: varnaScore ?? this.varnaScore,
      vashyaScore: vashyaScore ?? this.vashyaScore,
      taraScore: taraScore ?? this.taraScore,
      yoniScore: yoniScore ?? this.yoniScore,
      grahaMaitriScore: grahaMaitriScore ?? this.grahaMaitriScore,
      ganaScore: ganaScore ?? this.ganaScore,
      bhakootScore: bhakootScore ?? this.bhakootScore,
      nadiScore: nadiScore ?? this.nadiScore,
      hasManglikDosha: hasManglikDosha ?? this.hasManglikDosha,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

