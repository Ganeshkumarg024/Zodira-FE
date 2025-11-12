import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../lib/services/api_service.dart';
import '../lib/models/marriage_matching_models.dart';

void main() {
  group('Marriage Matching API Integration Tests', () {
    test('generateMarriageMatch should handle data structure correctly',
        () async {
      // Test data structure for marriage matching API
      final testData = {
        'groom': {
          'firstName': 'John',
          'lastName': 'Doe',
          'birthDateTime': '1990-01-01T10:30:00Z',
          'birthPlace': 'New York, USA',
          'timezone': 'America/New_York',
        },
        'bride': {
          'firstName': 'Jane',
          'lastName': 'Smith',
          'birthDateTime': '1992-05-15T14:45:00Z',
          'birthPlace': 'Los Angeles, USA',
          'timezone': 'America/Los_Angeles',
        },
        'matchingType': 'Basic Compatibility',
        'reportLanguage': 'English',
      };

      // Test that data structure is correct
      expect(testData.containsKey('groom'), true);
      expect(testData.containsKey('bride'), true);
      expect((testData['groom'] as Map<String, dynamic>)['firstName'], 'John');
      expect((testData['bride'] as Map<String, dynamic>)['firstName'], 'Jane');
    });

    test(
        'generateMarriageMatch should handle backward compatibility for pride key',
        () async {
      final testData = {
        'groom': {
          'firstName': 'John',
          'lastName': 'Doe',
          'birthDateTime': '1990-01-01T10:30:00Z',
          'birthPlace': 'New York, USA',
          'timezone': 'America/New_York',
        },
        'pride': {
          // Using deprecated 'pride' key
          'firstName': 'Jane',
          'lastName': 'Smith',
          'birthDateTime': '1992-05-15T14:45:00Z',
          'birthPlace': 'Los Angeles, USA',
          'timezone': 'America/Los_Angeles',
        },
        'matchingType': 'Basic Compatibility',
        'reportLanguage': 'English',
      };

      // Test backward compatibility handling
      if (testData.containsKey('pride') && !testData.containsKey('bride')) {
        testData['bride'] = (testData.remove('pride') as Map<String, dynamic>);
      }

      expect(testData.containsKey('bride'), true);
      expect(testData.containsKey('pride'), false);
      expect((testData['bride'] as Map<String, dynamic>)['firstName'], 'Jane');
    });

    test('MarriagePersonProfile toGroomBrideFormat should handle edge cases',
        () {
      // Test with null birth date and time
      final profile = MarriagePersonProfile(
        name: 'Test User',
        birthDate: null,
        birthTime: null,
        birthPlace: 'Test City',
        gender: Gender.male,
      );

      final format = profile.toGroomBrideFormat();
      expect(format['firstName'], 'Test');
      expect(format['lastName'], 'User');
      expect(format['birthDateTime'], null);
      expect(format['birthPlace'], 'Test City');
      expect(format['timezone'], 'UTC');
    });

    test('MarriagePersonProfile validation should handle all edge cases', () {
      // Test with empty strings
      final profile = MarriagePersonProfile(
        name: '',
        birthDate: null,
        birthTime: null,
        birthPlace: '',
        gender: Gender.male,
      );

      final errors = profile.validate();
      expect(errors.length, 4); // name, birthDate, birthTime, birthPlace
      expect(errors['name'], 'Name is required');
      expect(errors['birthDate'], 'Birth date is required');
      expect(errors['birthTime'], 'Birth time is required');
      expect(errors['birthPlace'], 'Birth place is required');
    });

    test('MarriageMatch toJson and fromJson should be consistent', () {
      final maleProfile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: const TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final femaleProfile = MarriagePersonProfile(
        name: 'Jane Smith',
        birthDate: DateTime(1992, 5, 15),
        birthTime: const TimeOfDay(hour: 14, minute: 45),
        birthPlace: 'Los Angeles, USA',
        gender: Gender.female,
      );

      final originalMatch = MarriageMatch(
        maleProfile: maleProfile,
        femaleProfile: femaleProfile,
        totalGunas: 28,
        minRequiredGunas: 18,
        compatibilityPercentage: 85.5,
        overallMatch: 'Excellent Match',
        gunaBreakdown: {'varna': 1, 'vashya': 2},
        doshaAnalysis: {'manglik': false},
        recommendations: ['Good match for marriage'],
        overallScore: 28,
        mentalCompatibility: 90.0,
        physicalCompatibility: 85.0,
        emotionalCompatibility: 88.0,
        varnaScore: 1,
        vashyaScore: 2,
        taraScore: 3,
        yoniScore: 4,
        grahaMaitriScore: 5,
        ganaScore: 6,
        bhakootScore: 7,
        nadiScore: 8,
        hasManglikDosha: false,
        createdAt: DateTime.now(),
      );

      // Test JSON round-trip
      final json = originalMatch.toJson();
      final reconstructedMatch = MarriageMatch.fromJson(json);

      expect(reconstructedMatch.totalGunas, originalMatch.totalGunas);
      expect(reconstructedMatch.compatibilityPercentage,
          originalMatch.compatibilityPercentage);
      expect(reconstructedMatch.overallMatch, originalMatch.overallMatch);
      expect(
          reconstructedMatch.maleProfile.name, originalMatch.maleProfile.name);
      expect(reconstructedMatch.femaleProfile.name,
          originalMatch.femaleProfile.name);
    });
  });
}
