import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../lib/models/marriage_matching_models.dart';

void main() {
  group('MarriagePersonProfile Validation Tests', () {
    test('Valid profile should pass validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
        latitude: 40.7128,
        longitude: -74.0060,
        timezone: 'America/New_York',
      );

      final errors = profile.validate();
      expect(errors.isEmpty, true);
      expect(profile.hasMinimumData, true);
    });

    test('Profile with missing name should fail validation', () {
      final profile = MarriagePersonProfile(
        name: '',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final errors = profile.validate();
      expect(errors.containsKey('name'), true);
      expect(errors['name'], 'Name is required');
    });

    test('Profile with missing birth date should fail validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: null,
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final errors = profile.validate();
      expect(errors.containsKey('birthDate'), true);
      expect(errors['birthDate'], 'Birth date is required');
    });

    test('Profile with missing birth time should fail validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: null,
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final errors = profile.validate();
      expect(errors.containsKey('birthTime'), true);
      expect(errors['birthTime'], 'Birth time is required');
    });

    test('Profile with missing birth place should fail validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: '',
        gender: Gender.male,
      );

      final errors = profile.validate();
      expect(errors.containsKey('birthPlace'), true);
      expect(errors['birthPlace'], 'Birth place is required');
    });

    test('Profile with invalid latitude should fail validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
        latitude: 100.0, // Invalid latitude
        longitude: -74.0060,
      );

      final errors = profile.validate();
      expect(errors.containsKey('latitude'), true);
      expect(errors['latitude'], 'Latitude must be between -90 and 90');
    });

    test('Profile with invalid longitude should fail validation', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
        latitude: 40.7128,
        longitude: 200.0, // Invalid longitude
      );

      final errors = profile.validate();
      expect(errors.containsKey('longitude'), true);
      expect(errors['longitude'], 'Longitude must be between -180 and 180');
    });

    test('Profile with minimum data should pass hasMinimumData check', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      expect(profile.hasMinimumData, true);
    });

    test('Profile missing minimum data should fail hasMinimumData check', () {
      final profile = MarriagePersonProfile(
        name: '',
        birthDate: null,
        birthTime: null,
        birthPlace: '',
        gender: Gender.male,
      );

      expect(profile.hasMinimumData, false);
    });
  });

  group('MarriagePersonProfile JSON Conversion Tests', () {
    test('toGroomBrideFormat should convert profile correctly', () {
      final profile = MarriagePersonProfile(
        name: 'John Kumar Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
        latitude: 40.7128,
        longitude: -74.0060,
        timezone: 'America/New_York',
      );

      final format = profile.toGroomBrideFormat();

      expect(format['firstName'], 'John');
      expect(format['lastName'], 'Kumar Doe');
      expect(format['birthDateTime'], isNotNull);
      expect(format['birthPlace'], 'New York, USA');
      expect(format['timezone'], 'America/New_York');
    });

    test('toGroomBrideFormat should handle single name correctly', () {
      final profile = MarriagePersonProfile(
        name: 'John',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final format = profile.toGroomBrideFormat();

      expect(format['firstName'], 'John');
      expect(format['lastName'], '');
    });

    test('toGroomBrideFormat should handle null birth date/time', () {
      final profile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: null,
        birthTime: null,
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final format = profile.toGroomBrideFormat();

      expect(format['birthDateTime'], null);
    });

    test('fromJson should parse profile correctly', () {
      final json = {
        'name': 'John Doe',
        'birthDate': '1990-01-01T00:00:00.000',
        'birthTime': '10:30',
        'birthPlace': 'New York, USA',
        'gender': 'male',
        'latitude': 40.7128,
        'longitude': -74.0060,
        'timezone': 'America/New_York',
      };

      final profile = MarriagePersonProfile.fromJson(json);

      expect(profile.name, 'John Doe');
      expect(profile.birthDate, DateTime(1990, 1, 1));
      expect(profile.birthTime, TimeOfDay(hour: 10, minute: 30));
      expect(profile.birthPlace, 'New York, USA');
      expect(profile.gender, Gender.male);
      expect(profile.latitude, 40.7128);
      expect(profile.longitude, -74.0060);
      expect(profile.timezone, 'America/New_York');
    });
  });

  group('MarriageMatch JSON Conversion Tests', () {
    test('toJson should convert match correctly', () {
      final maleProfile = MarriagePersonProfile(
        name: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        birthTime: TimeOfDay(hour: 10, minute: 30),
        birthPlace: 'New York, USA',
        gender: Gender.male,
      );

      final femaleProfile = MarriagePersonProfile(
        name: 'Jane Smith',
        birthDate: DateTime(1992, 5, 15),
        birthTime: TimeOfDay(hour: 14, minute: 45),
        birthPlace: 'Los Angeles, USA',
        gender: Gender.female,
      );

      final match = MarriageMatch(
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

      final json = match.toJson();

      expect(json['totalGunas'], 28);
      expect(json['compatibilityPercentage'], 85.5);
      expect(json['overallMatch'], 'Excellent Match');
      expect(json['maleProfile']['name'], 'John Doe');
      expect(json['femaleProfile']['name'], 'Jane Smith');
    });

    test('fromJson should parse match correctly', () {
      final json = {
        'maleProfile': {
          'name': 'John Doe',
          'birthDate': '1990-01-01T00:00:00.000',
          'birthTime': '10:30',
          'birthPlace': 'New York, USA',
          'gender': 'male',
        },
        'femaleProfile': {
          'name': 'Jane Smith',
          'birthDate': '1992-05-15T00:00:00.000',
          'birthTime': '14:45',
          'birthPlace': 'Los Angeles, USA',
          'gender': 'female',
        },
        'totalGunas': 28,
        'minRequiredGunas': 18,
        'compatibilityPercentage': 85.5,
        'overallMatch': 'Excellent Match',
        'gunaBreakdown': {'varna': 1, 'vashya': 2},
        'doshaAnalysis': {'manglik': false},
        'recommendations': ['Good match for marriage'],
        'overallScore': 28,
        'mentalCompatibility': 90.0,
        'physicalCompatibility': 85.0,
        'emotionalCompatibility': 88.0,
        'varnaScore': 1,
        'vashyaScore': 2,
        'taraScore': 3,
        'yoniScore': 4,
        'grahaMaitriScore': 5,
        'ganaScore': 6,
        'bhakootScore': 7,
        'nadiScore': 8,
        'hasManglikDosha': false,
        'createdAt': DateTime.now().toIso8601String(),
      };

      final match = MarriageMatch.fromJson(json);

      expect(match.totalGunas, 28);
      expect(match.compatibilityPercentage, 85.5);
      expect(match.overallMatch, 'Excellent Match');
      expect(match.maleProfile.name, 'John Doe');
      expect(match.femaleProfile.name, 'Jane Smith');
    });
  });
}
