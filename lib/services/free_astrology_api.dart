// ✅ FreeAstrologyAPI client: strict payload shaping and robust logging
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../config/env_config.dart';

class FreeAstrologyApi {
  // Build exact request body for /planets endpoint
  static Map<String, dynamic> buildPlanetsRequestBody({
    required String date, // YYYY-MM-DD
    required String time, // HH:MM[:SS]
    required double latitude,
    required double longitude,
    required dynamic timezone, // IANA name or numeric
  }) {
    final d = _parseDate(date);
    final t = _parseTime(time);
    final tz = parseTimezoneToDouble(timezone);
    // json.freeastrologyapi.com/planets expects:
    // { "year","month","date","hours","minutes","seconds","latitude","longitude","timezone","settings":{...} }
    final body = <String, dynamic>{
      'year': d['year'],
      'month': d['month'],
      'date': d['date'], // Use "date" per latest spec
      'hours': t['hour'],
      'minutes': t['minute'],
      'seconds': t['seconds'],
      'latitude': latitude.toDouble(),
      'longitude': longitude.toDouble(),
      'timezone': tz,
      'settings': {
        'observation_point': 'topocentric',
        'ayanamsha': 'lahiri',
      },
    };
    return _stripNulls(body);
  }

  // Public helper: parse timezone to double hours
  static double parseTimezoneToDouble(dynamic tz) {
    try {
      if (tz is num) return tz.toDouble();
      if (tz is String) {
        final s = tz.trim();
        // Known IANA names
        if (s == 'Asia/Kolkata' || s == 'Asia/Calcutta') return 5.5;
        // Formats: UTC+05:30 or +05:30 or -04:00
        final reg = RegExp(r'^(?:UTC)?([+-])?(\d{1,2})(?::?(\d{2}))?$',
            caseSensitive: false);
        final m = reg.firstMatch(s.replaceAll(' ', ''));
        if (m != null) {
          final sign = m.group(1) == '-' ? -1 : 1;
          final hours = int.parse(m.group(2)!);
          final minutes = m.group(3) != null ? int.parse(m.group(3)!) : 0;
          final val = sign * (hours + (minutes / 60.0));
          return val.toDouble();
        }
        // As plain double string e.g., '5.5'
        final parsed = double.tryParse(s);
        if (parsed != null) return parsed;
      }
    } catch (_) {}
    // Default when unknown
    return 5.5;
  }

  static Future<Map<String, dynamic>> fetchPlanets({
    required String date,
    required String time,
    required double latitude,
    required double longitude,
    required dynamic timezone,
  }) async {
    final body = buildPlanetsRequestBody(
      date: date,
      time: time,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
    return _postJson('/planets', body);
  }

  static Future<Map<String, dynamic>> _postJson(
      String path, Map<String, dynamic> body) async {
    final base = EnvConfig.freeAstrologyApiBaseUrl;
    final url = '$base$path';
    final headers = {
      'Content-Type': 'application/json',
      'x-api-key': EnvConfig.freeAstrologyApiKey,
    };
    final sw = Stopwatch()..start();
    http.Response res;
    Future<http.Response> doPost() {
      return http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
    }

    try {
      res = await doPost();
      if (res.statusCode == 429 || res.statusCode >= 500) {
        // simple backoff one retry
        await Future.delayed(const Duration(seconds: 2));
        res = await doPost();
      }
      _log('POST', url, res.statusCode, sw.elapsedMilliseconds);
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      if (!ok) {
        final msg = _errorForStatus(res.statusCode, res.body);
        throw Exception(msg);
      }
      return res.body.isNotEmpty
          ? (jsonDecode(res.body) as Map<String, dynamic>)
          : <String, dynamic>{};
    } on TimeoutException {
      _log('POST', url, 408, sw.elapsedMilliseconds);
      throw Exception('Request timeout contacting FreeAstrologyAPI');
    } catch (e) {
      // If we have a response, log it above; here just rethrow
      rethrow;
    } finally {
      if (sw.isRunning) sw.stop();
    }
  }

  static String _errorForStatus(int code, String body) {
    // Include a compact body preview to aid debugging upstream logs
    final preview = body.isNotEmpty
        ? ' body=${body.substring(0, body.length.clamp(0, 200))}'
        : '';
    switch (code) {
      case 400:
        return '400 Invalid request body for FreeAstrologyAPI /planets$preview';
      case 403:
        return '403 Forbidden or invalid API key for FreeAstrologyAPI$preview';
      case 404:
        return '404 Endpoint not found on FreeAstrologyAPI$preview';
      case 429:
        return '429 Rate limited by FreeAstrologyAPI$preview';
      default:
        if (code >= 500) {
          return '$code Server error from FreeAstrologyAPI$preview';
        }
        return '$code Unexpected error from FreeAstrologyAPI$preview';
    }
  }

  static Map<String, dynamic> _parseDate(String date) {
    final parts = date.split('-');
    if (parts.length != 3) throw FormatException('Invalid date: $date');
    return {
      'year': int.parse(parts[0]),
      'month': int.parse(parts[1]),
      'date': int.parse(parts[2]),
    };
  }

  static Map<String, int> _parseTime(String time) {
    final parts = time.split(':');
    if (parts.length < 2) throw FormatException('Invalid time: $time');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final seconds = parts.length >= 3 ? int.parse(parts[2]) : 0;
    return {'hour': hour, 'minute': minute, 'seconds': seconds};
  }

  static Map<String, dynamic> _stripNulls(Map<String, dynamic> m) {
    final out = <String, dynamic>{};
    m.forEach((k, v) {
      if (v != null) out[k] = v;
    });
    return out;
  }

  static void _log(String method, String url, int status, int elapsedMs) {
    try {
      developer.log('$method $url status=$status latency=${elapsedMs}ms',
          name: 'FreeAstrologyAPI');
    } catch (_) {
      // ignore logging errors
    }
  }
}
