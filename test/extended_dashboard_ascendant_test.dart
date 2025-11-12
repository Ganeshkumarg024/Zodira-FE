import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dashboard/models/extended_dashboard.dart';

void main() {
  group('ExtendedDashboardData Ascendant extraction', () {
    test('extracts ascendant from explicit ascendant node', () {
      final payload = {
        'extras': {
          'ascendant': {
            'zodiac_sign': {
              'name': 'Libra',
              'number': 7,
              'lord': 'Venus',
            }
          }
        }
      };

      final ed = ExtendedDashboardData.fromJson(payload);
      // Trace for debugging
      // ignore: avoid_print
      print('Explicit ascendant => ${ed.toJson()}');

      expect(ed.ascendantName, 'Libra');
      // sign number is optional across APIs; verify if present
      expect(ed.ascendantNumber,
          isNull); // not provided in our map aside from nested 'number'
    });

    test('derives ascendant from houses first house (house 1)', () {
      final payload = {
        'extras': {
          'houses': [
            {'number': 1, 'zodiac_sign_name': 'Aries', 'zodiac_sign_number': 1},
            {
              'number': 2,
              'zodiac_sign_name': 'Taurus',
              'zodiac_sign_number': 2
            },
          ]
        }
      };

      final ed = ExtendedDashboardData.fromJson(payload);
      // ignore: avoid_print
      print('Houses-derived ascendant => ${ed.toJson()}');

      expect(ed.ascendantName, 'Aries');
    });

    test('finds ascendant from planets_extended/output list entry', () {
      final payload = {
        'extras': {
          'planets_extended': {
            'output': [
              {'name': 'Sun', 'sign': 'Sagittarius'},
              {'name': 'Ascendant', 'sign': 'Cancer', 'sign_number': 4},
              {'name': 'Moon', 'sign': 'Aquarius'},
            ]
          }
        }
      };

      final ed = ExtendedDashboardData.fromJson(payload);
      // ignore: avoid_print
      print('Planets-derived ascendant => ${ed.toJson()}');

      expect(ed.ascendantName, 'Cancer');
    });

    test('accepts flat keys ascendantName/ascendantNumber when provided', () {
      final payload = {
        'extras': {
          'ascendantName': 'Pisces',
          'ascendantNumber': 12,
        }
      };

      final ed = ExtendedDashboardData.fromJson(payload);
      // ignore: avoid_print
      print('Flat ascendant fields => ${ed.toJson()}');

      expect(ed.ascendantName, 'Pisces');
      expect(ed.ascendantNumber, 12);
    });

    test('gracefully ignores "Unknown" and empty values in UI layer (sanity)',
        () {
      // This test documents expected behavior; filtering occurs in UI,
      // here we ensure the model preserves raw values as-is.
      final payload = {
        'extras': {
          'ascendantName': 'Unknown',
        }
      };

      final ed = ExtendedDashboardData.fromJson(payload);
      expect(ed.ascendantName, 'Unknown');
    });
  });
}
