import 'package:flutter/material.dart';

// ✅ UPDATED: Enhanced Profile Model with New Backend Structure
class EnhancedProfile {
  final String id;
  final String userId;
  final String name;
  final DateTime birthDate;
  final TimeOfDay birthTime;
  final String birthPlace;
  final String gender;
  final String? relationship;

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
  final Map<String, dynamic>? chartData;

  // Enhanced data from backend
  final Map<String, dynamic>? astrologyChart;
  final List<dynamic>? predictions;
  final List<dynamic>? marriageMatches;

  // Metadata
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? latitude;
  final double? longitude;
  final String? timezone;

  EnhancedProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.gender,
    this.relationship,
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
    this.chartData,
    this.astrologyChart,
    this.predictions,
    this.marriageMatches,
    this.createdAt,
    this.updatedAt,
    this.latitude,
    this.longitude,
    this.timezone,

  });

  // ✅ UPDATED: Handle both old and new field names during transition
  factory EnhancedProfile.fromJson(Map<String, dynamic> json) {
    return EnhancedProfile(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      birthDate: DateTime.parse(json['birth_date'] ??
          json['birthDate'] ??
          DateTime.now().toIso8601String()),
      birthTime: TimeOfDay.fromDateTime(
        DateTime.parse(
            '2023-01-01 ${json['birth_time'] ?? json['birthTime'] ?? '12:00:00'}'),
      ),
      birthPlace: json['birth_place'] ?? json['birthPlace'] ?? '',
      gender: json['gender'] ?? '',
      relationship: json['relationship'],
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
      chartData: json['chart_data'],
      astrologyChart: json['astrology_chart'],
      predictions: json['predictions'] != null
          ? List<dynamic>.from(json['predictions'])
          : null,
      marriageMatches: json['marriage_matches'] != null
          ? List<dynamic>.from(json['marriage_matches'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      timezone: json['timezone'],

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'birth_date': birthDate.toIso8601String().split('T')[0],
      'birth_time':
          '${birthTime.hour.toString().padLeft(2, '0')}:${birthTime.minute.toString().padLeft(2, '0')}:00',
      'birth_place': birthPlace,
      'gender': gender,
      'relationship': relationship,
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
      'chart_data': chartData,
      'astrology_chart': astrologyChart,
      // Safely serialize dynamic lists (Map passthrough or has toJson)
      'predictions': predictions
          ?.map((p) => p is Map<String, dynamic>
              ? p
              : (p is Object && (p as dynamic)?.toJson != null)
                  ? (p as dynamic).toJson()
                  : p.toString())
          .toList(),
      'marriage_matches': marriageMatches
          ?.map((m) => m is Map<String, dynamic>
              ? m
              : (m is Object && (m as dynamic)?.toJson != null)
                  ? (m as dynamic).toJson()
                  : m.toString())
          .toList(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'timezone': timezone,

    };
  }

  // Helper methods
  String get formattedBirthDate =>
      '${birthDate.day}/${birthDate.month}/${birthDate.year}';

  String get formattedBirthTime =>
      '${birthTime.hour}:${birthTime.minute.toString().padLeft(2, '0')}';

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

  bool get hasCompleteChart =>
      astrologyChart != null && astrologyChart!.isNotEmpty;

  bool get hasPredictions => predictions != null && predictions!.isNotEmpty;

  bool get hasMarriageMatches =>
      marriageMatches != null && marriageMatches!.isNotEmpty;

  // ✅ NEW: Calculation status
  String get calculationStatus {
    if (astrologyCalculationMethod != null) {
      return '✅ Real $astrologyCalculationMethod Calculations';
    }
    return '⏳ Calculating Real Astrology...';
  }

  // ✅ NEW: Get comprehensive astrology info
  String get comprehensiveAstrologyInfo {
    final List<String> info = [];

    if (zodiacSign != null) info.add('🌟 Zodiac: $zodiacSign');
    if (moonSign != null) info.add('🌙 Moon Sign: $moonSign');
    if (nakshatra != null) info.add('⭐ Nakshatra: $nakshatra');
    if (ascendant != null) info.add('⬆️ Ascendant: $ascendant');
    if (varna != null) info.add('🧬 Varna: $varna');
    if (guna != null) info.add('⚡ Guna: $guna');
    if (element != null) info.add('🔥 Element: $element');
    if (modality != null) info.add('☯️ Modality: $modality');

    return info.isNotEmpty ? info.join('\n') : 'Calculating astrology data...';
  }

  // ✅ NEW: Check if profile has all required astrology data
  bool get hasCompleteAstrologyData {
    return zodiacSign != null &&
        moonSign != null &&
        nakshatra != null &&
        ascendant != null &&
        planetaryPositions != null &&
        houses != null;
  }
}
