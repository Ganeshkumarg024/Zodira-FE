import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/marriage_matching_models.dart';
import '../models/enhanced_profile.dart';
import '../services/astrology_service.dart';
import '../services/storage_service.dart';
import '../services/chatgpt_service.dart';
import '../services/firebase_marriage_service.dart';
import '../config/env_config.dart';

/// Provider for marriage matching functionality using Firebase
class MarriageMatchingProvider extends ChangeNotifier {
  final AstrologyService _astrologyService;

  MarriageMatchingProvider(this._astrologyService);

  // State variables
  MarriagePersonProfile? _maleProfile;
  MarriagePersonProfile? _femaleProfile;
  String _matchingType = 'Basic Compatibility';
  String _reportLanguage = 'English';
  List<MarriageMatch> _matches = [];
  MarriageMatch? _currentMatch;
  bool _isLoading = false;
  String? _error;
  String? _aiAnalysis;

  // Getters
  MarriagePersonProfile? get maleProfile => _maleProfile;
  MarriagePersonProfile? get femaleProfile => _femaleProfile;
  String get matchingType => _matchingType;
  String get reportLanguage => _reportLanguage;
  List<MarriageMatch> get matches => _matches;
  MarriageMatch? get currentMatch => _currentMatch;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get aiAnalysis => _aiAnalysis;

  // Setters with notifyListeners
  void updateMaleProfile(MarriagePersonProfile profile) {
    _maleProfile = profile;
    notifyListeners();
  }

  void updateFemaleProfile(MarriagePersonProfile profile) {
    _femaleProfile = profile;
    notifyListeners();
  }

  void updateMatchingType(String type) {
    _matchingType = type;
    notifyListeners();
  }

  void updateReportLanguage(String language) {
    _reportLanguage = language;
    notifyListeners();
  }

  // Generate marriage match using Firebase (No API calls)
// Update the generateMarriageMatch method in marriage_matching_provider.dart
  Future<MarriageMatch?> generateMarriageMatch({
    required MarriagePersonProfile male,
    required MarriagePersonProfile female,
    String matchingType = 'Basic Compatibility',
    String reportLanguage = 'English',
  }) async {
    _isLoading = true;
    _error = null;
    _aiAnalysis = null;
    notifyListeners();

    print('Starting marriage match generation...');
    print('Male: ${male.name}, Female: ${female.name}');

    try {
      // Debug Firebase connection first
      await FirebaseMarriageService.debugCollections();

      // Create a mock marriage match with calculated compatibility
      final marriageMatch = await _calculateCompatibility(male, female);
      print('Compatibility calculated: ${marriageMatch.compatibilityPercentage}%');

      _currentMatch = marriageMatch;

      // Save to Firebase
      print('Saving to Firebase...');
      final matchId = await FirebaseMarriageService.uploadMarriageMatch(marriageMatch);

      if (matchId != null) {
        print('Successfully saved to Firebase with ID: $matchId');

        // Create updated match with ID
        final marriageMatchWithId = marriageMatch.copyWith(id: matchId);
        _currentMatch = marriageMatchWithId;
        _matches.insert(0, marriageMatchWithId);

        // Generate AI analysis if needed (optional)
        if (EnvConfig.enableAiAnalysis) {
          try {
            print('Generating AI analysis...');
            final mainMap = _toPromptMap(male);
            final partnerMap = _toPromptMap(female);

            _aiAnalysis = await ChatGPTService.generateMarriageCompatibility(
              mainProfileData: mainMap,
              partnerProfileData: partnerMap,
              gunaBreakdown: marriageMatch.gunaBreakdown,
              doshaAnalysis: marriageMatch.doshaAnalysis,
              language: _reportLanguage,
            );
            print('AI analysis generated successfully');
          } catch (aiError) {
            print('AI analysis failed: $aiError');
            _aiAnalysis = null; // Non-fatal if AI fails
          }
        }

        notifyListeners();

        // Return the successful match
        return marriageMatchWithId;
      } else {
        _error = 'Failed to save match to database - check Firebase connection and authentication';
        print('Firebase save returned null');
        return null;
      }
    } catch (e, stackTrace) {
      _error = 'Error generating match: $e';
      print('Error in generateMarriageMatch: $e');
      print('Stack trace: $stackTrace');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // Calculate compatibility scores (mock implementation - replace with your logic)
  Future<MarriageMatch> _calculateCompatibility(
      MarriagePersonProfile male, MarriagePersonProfile female) async {

    // Mock compatibility calculation - replace with your actual logic
    final totalGunas = _calculateTotalGunas(male, female);
    final compatibilityPercentage = (totalGunas / 36) * 100;

    return MarriageMatch(
      maleProfile: male,
      femaleProfile: female,
      totalGunas: totalGunas,
      minRequiredGunas: 18,
      compatibilityPercentage: compatibilityPercentage,
      overallMatch: _getOverallMatch(compatibilityPercentage),
      gunaBreakdown: _calculateGunaBreakdown(male, female),
      doshaAnalysis: _calculateDoshaAnalysis(male, female),
      recommendations: _generateRecommendations(totalGunas),
      overallScore: totalGunas,
      mentalCompatibility: _calculateMentalCompatibility(male, female),
      physicalCompatibility: _calculatePhysicalCompatibility(male, female),
      emotionalCompatibility: _calculateEmotionalCompatibility(male, female),
      varnaScore: _calculateVarnaScore(male, female),
      vashyaScore: _calculateVashyaScore(male, female),
      taraScore: _calculateTaraScore(male, female),
      yoniScore: _calculateYoniScore(male, female),
      grahaMaitriScore: _calculateGrahaMaitriScore(male, female),
      ganaScore: _calculateGanaScore(male, female),
      bhakootScore: _calculateBhakootScore(male, female),
      nadiScore: _calculateNadiScore(male, female),
      hasManglikDosha: _checkManglikDosha(male, female),
      createdAt: DateTime.now(),
    );
  }

  // Mock calculation methods - replace with your actual Vedic astrology logic
  int _calculateTotalGunas(MarriagePersonProfile male, MarriagePersonProfile female) {
    // Simple mock calculation based on name length and birth date
    final baseScore = 20;
    final nameScore = ((male.name.length + female.name.length) % 16);
    return baseScore + nameScore;
  }

  String _getOverallMatch(double percentage) {
    if (percentage >= 75) return 'Excellent Match';
    if (percentage >= 60) return 'Good Match';
    if (percentage >= 45) return 'Average Match';
    return 'Poor Match';
  }

  Map<String, dynamic> _calculateGunaBreakdown(MarriagePersonProfile male, MarriagePersonProfile female) {
    return {
      'varna': _calculateVarnaScore(male, female),
      'vashya': _calculateVashyaScore(male, female),
      'tara': _calculateTaraScore(male, female),
      'yoni': _calculateYoniScore(male, female),
      'grahaMaitri': _calculateGrahaMaitriScore(male, female),
      'gana': _calculateGanaScore(male, female),
      'bhakoot': _calculateBhakootScore(male, female),
      'nadi': _calculateNadiScore(male, female),
    };
  }

  Map<String, dynamic> _calculateDoshaAnalysis(MarriagePersonProfile male, MarriagePersonProfile female) {
    return {
      'manglik': _checkManglikDosha(male, female),
      'bhatDosha': false,
      'chaalDosha': false,
      'papasamya': true,
    };
  }

  List<String> _generateRecommendations(int totalGunas) {
    if (totalGunas >= 30) {
      return ['Excellent compatibility! Proceed with marriage plans.'];
    } else if (totalGunas >= 24) {
      return ['Good compatibility. Consider some remedies for better harmony.'];
    } else if (totalGunas >= 18) {
      return ['Minimum compatibility achieved. Consult an astrologer for detailed analysis.'];
    } else {
      return ['Low compatibility. Serious consideration required before proceeding.'];
    }
  }

  // Mock individual score calculations
  double _calculateMentalCompatibility(MarriagePersonProfile male, MarriagePersonProfile female) => 75.0;
  double _calculatePhysicalCompatibility(MarriagePersonProfile male, MarriagePersonProfile female) => 80.0;
  double _calculateEmotionalCompatibility(MarriagePersonProfile male, MarriagePersonProfile female) => 70.0;
  int _calculateVarnaScore(MarriagePersonProfile male, MarriagePersonProfile female) => 1;
  int _calculateVashyaScore(MarriagePersonProfile male, MarriagePersonProfile female) => 1;
  int _calculateTaraScore(MarriagePersonProfile male, MarriagePersonProfile female) => 3;
  int _calculateYoniScore(MarriagePersonProfile male, MarriagePersonProfile female) => 2;
  int _calculateGrahaMaitriScore(MarriagePersonProfile male, MarriagePersonProfile female) => 4;
  int _calculateGanaScore(MarriagePersonProfile male, MarriagePersonProfile female) => 2;
  int _calculateBhakootScore(MarriagePersonProfile male, MarriagePersonProfile female) => 3;
  int _calculateNadiScore(MarriagePersonProfile male, MarriagePersonProfile female) => 8;
  bool _checkManglikDosha(MarriagePersonProfile male, MarriagePersonProfile female) => false;

  // Load marriage matches from Firebase
  Future<void> loadMarriageMatches() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get matches stream and listen for updates
      final matchesStream = FirebaseMarriageService.getMarriageMatchesStream();
      final subscription = matchesStream.listen((matches) {
        _matches = matches;
        notifyListeners();
      });

      // Wait for initial data
      await matchesStream.first;
      subscription.cancel();

    } catch (e) {
      _error = 'Error loading matches: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get marriage match by ID
  Future<MarriageMatch?> getMarriageMatch(String matchId) async {
    return await FirebaseMarriageService.getMarriageMatch(matchId);
  }

  // // Delete marriage match
  // Future<bool> deleteMarriageMatch(String matchId) async {
  //   final success = await FirebaseMarriageService.deleteMarriageMatch(matchId);
  //   if (success) {
  //     _matches.removeWhere((match) => match.id == matchId);
  //     notifyListeners();
  //   }
  //   return success;
  // }
  //
  // // Upload initial profile data to Firebase
  // Future<String?> uploadInitialProfile(Map<String, dynamic> profileData) async {
  //   return await FirebaseMarriageService.uploadPersonProfile(profileData);
  // }

  // Validation methods
  bool get isFormValid {
    return _maleProfile != null &&
        _femaleProfile != null &&
        _maleProfile!.name.isNotEmpty &&
        _femaleProfile!.name.isNotEmpty &&
        _maleProfile!.birthDate != null &&
        _femaleProfile!.birthDate != null;
  }

  String? validateProfile(MarriagePersonProfile? profile, bool isMale) {
    if (profile == null) {
      return '${isMale ? 'Male' : 'Female'} profile is required';
    }

    if (profile.name.isEmpty) {
      return 'Name is required';
    }

    if (profile.birthDate == null) {
      return 'Birth date is required';
    }

    if (profile.birthTime == null) {
      return 'Birth time is required';
    }

    if (profile.birthPlace == null || profile.birthPlace!.isEmpty) {
      return 'Birth place is required';
    }

    return null;
  }

  // Helper methods
  MarriagePersonProfile _toMarriagePersonProfileFromEnhanced(
      EnhancedProfile profile, {Gender defaultGender = Gender.male}) {
    final genderStr = profile.gender?.toLowerCase() ?? '';
    final g = genderStr.startsWith('f')
        ? Gender.female
        : genderStr.startsWith('m')
        ? Gender.male
        : defaultGender;
    return MarriagePersonProfile(
      name: profile.name ?? '',
      birthDate: profile.birthDate,
      birthTime: profile.birthTime,
      birthPlace: profile.birthPlace,
      gender: g,
      zodiacSign: profile.zodiacSign,
      latitude: profile.latitude,
      longitude: profile.longitude,
      timezone: profile.timezone,
    );
  }

  Map<String, dynamic> _toPromptMap(MarriagePersonProfile p) {
    final bd = p.birthDate;
    final bt = p.birthTime;
    final dateStr = bd != null ? bd.toIso8601String().split('T').first : '';
    final timeStr = bt != null
        ? '${bt.hour.toString().padLeft(2, '0')}:${bt.minute.toString().padLeft(2, '0')}'
        : '';
    return {
      'name': p.name,
      'birth_date': dateStr,
      'birth_time': timeStr,
      'birth_place': p.birthPlace ?? '',
      'zodiac_sign': p.zodiacSign ?? '',
      'latitude': p.latitude,
      'longitude': p.longitude,
      'timezone': p.timezone ?? '',
    };
  }

  // Reset methods
  void reset() {
    _maleProfile = null;
    _femaleProfile = null;
    _matches = [];
    _currentMatch = null;
    _error = null;
    _matchingType = 'Basic Compatibility';
    _reportLanguage = 'English';
    _aiAnalysis = null;
    notifyListeners();
  }

  void clearResult() {
    _currentMatch = null;
    _aiAnalysis = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}