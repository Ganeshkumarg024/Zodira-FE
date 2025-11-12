// Tests for FreeAstrologyAPI payload shaping and timezone parsing
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dashboard/services/free_astrology_api.dart';
import 'package:flutter_dashboard/config/env_config.dart';

void main() {
  group('FreeAstrologyApi.parseTimezoneToDouble()', () {
    test('returns 5.5 for Asia/Kolkata and Asia/Calcutta', () {
      expect(FreeAstrologyApi.parseTimezoneToDouble('Asia/Kolkata'), 5.5);
      expect(FreeAstrologyApi.parseTimezoneToDouble('Asia/Calcutta'), 5.5);
    });

    test('parses numeric strings and numbers', () {
      expect(FreeAstrologyApi.parseTimezoneToDouble('5.5'), 5.5);
      expect(FreeAstrologyApi.parseTimezoneToDouble(5), 5.0);
      expect(FreeAstrologyApi.parseTimezoneToDouble(5.0), 5.0);
    });

    test('parses UTC offset formats', () {
      expect(FreeAstrologyApi.parseTimezoneToDouble('UTC+05:30'), 5.5);
      expect(FreeAstrologyApi.parseTimezoneToDouble('+05:30'), 5.5);
      expect(FreeAstrologyApi.parseTimezoneToDouble('-04:00'), -4.0);
      expect(FreeAstrologyApi.parseTimezoneToDouble('UTC-04:00'), -4.0);
    });

    test('defaults to 5.5 when unknown string provided', () {
      expect(FreeAstrologyApi.parseTimezoneToDouble('Unknown/Zone'), 5.5);
    });
  });

  group('FreeAstrologyApi.buildPlanetsRequestBody()', () {
    test('shapes payload exactly as required for json.freeastrologyapi.com',
        () {
      final body = FreeAstrologyApi.buildPlanetsRequestBody(
        date: '2008-09-29',
        time: '12:41:00',
        latitude: 28.6139,
        longitude: 77.2090,
        timezone: 'Asia/Kolkata',
      );

      expect(body['year'], 2008);
      expect(body['month'], 9);
      expect(body['date'], 29);
      expect(body['hours'], 12);
      expect(body['minutes'], 41);
      expect(body['seconds'], 0);

      // Ensure numeric doubles
      expect(body['latitude'], isA<double>());
      expect(body['longitude'], isA<double>());
      expect(body['timezone'], 5.5);

      // Must include required settings for external API
      expect(body.containsKey('settings'), true);
      final settings = body['settings'] as Map<String, dynamic>;
      expect(settings['observation_point'], 'topocentric');
      expect(settings['ayanamsha'], 'lahiri');
    });

    test('accepts time without seconds and coerces seconds=0', () {
      final body = FreeAstrologyApi.buildPlanetsRequestBody(
        date: '2008-09-29',
        time: '12:41',
        latitude: 28.6139,
        longitude: 77.2090,
        timezone: 'Asia/Kolkata',
      );
      expect(body['hours'], 12);
      expect(body['minutes'], 41);
      expect(body['seconds'], 0);
    });
  });

  group('Integration smoke test (skipped without API key)', () {
    test('fetchPlanets responds without 400 for valid inputs', () async {
      if (!EnvConfig.enableFreeAstrologyApi) {
        return; // skip if no API key passed via --dart-define=FREE_ASTROLOGY_API_KEY=...
      }

      try {
        final res = await FreeAstrologyApi.fetchPlanets(
          date: '2008-09-29',
          time: '12:41:00',
          latitude: 28.6139,
          longitude: 77.2090,
          timezone: 'Asia/Kolkata',
        );
        // Basic sanity: response is a JSON map (no 400 thrown)
        expect(res, isA<Map<String, dynamic>>());
      } catch (e) {
        // If the client threw a 400-specific error message, fail explicitly
        final msg = e.toString();
        expect(msg.contains('400 Invalid request body'), false,
            reason: 'Request body rejected by API');
        rethrow; // surface other errors for visibility
      }
    }, timeout: const Timeout(Duration(seconds: 20)));
  });
}
