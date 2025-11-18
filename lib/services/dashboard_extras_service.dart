import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../models/extended_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class MoonSummary {
  final String moonSign; // e.g., Sagittarius
  final String nakshatra; // e.g., Moola (Pada 2)
  final String rulingPlanet; // e.g., Mars
  final String subPlanet; // e.g., Moon
  final String house; // e.g., 5
  final String retrograde; // Yes/No
  final String? currentDasa; // Optional, e.g., Saturn (2024-01-01 → 2026-06-01)

  const MoonSummary({
    required this.moonSign,
    required this.nakshatra,
    required this.rulingPlanet,
    required this.subPlanet,
    required this.house,
    required this.retrograde,
    this.currentDasa,
  });

  Map<String, dynamic> toJson() {
    return {
      'moonSign': moonSign,
      'nakshatra': nakshatra,
      'rulingPlanet': rulingPlanet,
      'subPlanet': subPlanet,
      'house': house,
      'retrograde': retrograde,
      if (currentDasa != null) 'currentDasa': currentDasa,
    };
  }

  @override
  String toString() {
    try {
      final pretty = const JsonEncoder.withIndent('  ').convert(toJson());
      return 'MoonSummary:\n$pretty';
    } catch (_) {
      return 'MoonSummary($moonSign, $nakshatra, $rulingPlanet, $house, $retrograde, $currentDasa)';
    }
  }
}

class DashboardExtrasService {
  //Data from firebase

  static Future<Map<String, dynamic>?> getDashaAndHouseFromFirebase(String profileId, String userId) async {
    try {
      debugPrint('🚀 [FIREBASE] Starting Firebase fetch for profile: $profileId');
      if (userId == null || userId.isEmpty) {
        debugPrint('❌ [D10] No user ID available');
        return null;
      }

      final docId = '${userId}_${profileId}';
      final docSnapshot = await FirebaseFirestore.instance
          .collection('astrology_dashboard_extras')
          .doc(docId)
          .get();

      if (!docSnapshot.exists) {
        debugPrint('❌ [FIREBASE] No extras document found for profile: $docId');
        return null;
      }

      final data = docSnapshot.data();
      if (data == null) {
        debugPrint('❌ [FIREBASE] Extras document exists but data is null for profile: $profileId');
        return null;
      }

      debugPrint('✅ [FIREBASE] Successfully fetched document from Firebase');

      // Parse current dasha from vimsottari
      final Map<String, dynamic>? currentDasha = _parseCurrentDashaFromFirebase(data);

      // Parse house position from planets_extended
      final String housePosition = _parseHousePositionFromFirebase(data, currentDasha);

      // Get Moon data specifically
      final Map<String, dynamic>? moonData = _findAndParseMoonFromFirebase(data);

      // Get Ascendant data specifically
      final Map<String, dynamic>? ascendantData = _findAndParseAscendantFromFirebase(data);

      // Parse Moon information
      final String moonSign = _parseMoonSign(moonData);
      final String moonNakshatra = _parseNakshatra(moonData);
      final String moonHouse = _parseHouse(moonData!);

      // Parse Ascendant information
      final String ascendantSign = _parseMoonSign(ascendantData); // Reuse the same parsing logic
      final String ascendantHouse = _parseHouse(ascendantData!);

      final result = {
        'currentDasha': currentDasha,
        'housePosition': housePosition,
        'moonData': {
          'sign': moonSign,
          'nakshatra': moonNakshatra,
          'house': moonHouse,
        },
        'ascendantData': {
          'sign': ascendantSign,
          'house': ascendantHouse,
        },
        '_source': 'firebase',
      };

      debugPrint('🎯 [FIREBASE] Final parsed result with Moon/Asc: ${jsonEncode(result)}');
      return result;
    } catch (e) {
      debugPrint('❌ [FIREBASE] getDashaAndHouseFromFirebase error: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _findAndParseAscendantFromFirebase(Map<String, dynamic> data) {
    try {
      dynamic planetsExtended = data['planets_extended'];

      if (planetsExtended == null) {
        debugPrint('❌ [FIREBASE] No planets_extended data found for Ascendant');
        return null;
      }

      debugPrint('⬆️ [FIREBASE] Starting Ascendant data search...');

      // Handle JSON string if stored as string
      if (planetsExtended is String) {
        planetsExtended = jsonDecode(planetsExtended);
      }

      dynamic output = planetsExtended is Map ? (planetsExtended['output'] ?? planetsExtended) : planetsExtended;

      if (output is String) {
        output = jsonDecode(output);
      }

      if (output is! Map) {
        debugPrint('❌ [FIREBASE] Planets extended output is not a Map for Ascendant');
        return null;
      }

      // Convert to String key map
      final Map<String, dynamic> outputMap = {};
      output.forEach((key, value) {
        outputMap[key.toString()] = value;
      });

      // Look for Ascendant specifically
      final Map<String, dynamic>? ascendant = _findPlanetInFirebase(outputMap, 'ascendant');
      if (ascendant != null) {
        debugPrint('✅ [FIREBASE] Found Ascendant data!');
        debugPrint('⬆️ [FIREBASE] Ascendant data keys: ${ascendant.keys.toList()}');

        // Log all Ascendant fields for debugging
        ascendant.forEach((key, value) {
          debugPrint('⬆️ [FIREBASE] Ascendant.$key = $value');
        });

        return ascendant;
      } else {
        debugPrint('❌ [FIREBASE] Ascendant not found in planets data');
      }

      return null;
    } catch (e) {
      debugPrint('❌ [FIREBASE] _findAndParseAscendantFromFirebase error: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _parseCurrentDashaFromFirebase(Map<String, dynamic> data) {
    try {
      // dynamic vimsottari = data['vimsottari'];

      dynamic vimsottari = data['vimsottari']['output']; // for release

      if (vimsottari == null) {
        debugPrint('❌ [FIREBASE] No vimsottari data found in Firebase document');
        return null;
      }

      debugPrint('📅 [FIREBASE] Raw vimsottari type: ${vimsottari.runtimeType}');

      // Handle JSON string if stored as string
      if (vimsottari is String) {
        debugPrint('📅 [FIREBASE] Vimsottari is string, parsing JSON...');
        vimsottari = jsonDecode(vimsottari);
      }

      if (vimsottari is! Map) {
        debugPrint('❌ [FIREBASE] Vimsottari data is not a Map: ${vimsottari.runtimeType}');
        return null;
      }

      final now = DateTime.now().toUtc();
      debugPrint('⏰ [FIREBASE] Current time for dasha calculation: $now');
      debugPrint('📅 [FIREBASE] Vimsottari keys: ${vimsottari.keys.toList()}');

      // Convert to String key map
      final Map<String, dynamic> vimsottariMap = {};
      vimsottari.forEach((key, value) {
        vimsottariMap[key.toString()] = value;
        debugPrint('📅 [FIREBASE] Maha Dasha: $key');
      });

      // Iterate through all planetary periods to find current Maha Dasha
      for (final mahaEntry in vimsottariMap.entries) {
        final String mahaDashaLord = mahaEntry.key;
        final dynamic subPeriodsValue = mahaEntry.value;

        if (subPeriodsValue is! Map) {
          debugPrint('❌ [FIREBASE] Sub periods for $mahaDashaLord is not a Map');
          continue;
        }

        debugPrint('📅 [FIREBASE] Processing Maha Dasha: $mahaDashaLord');

        // Convert sub periods to String key map
        final Map<String, dynamic> subPeriods = {};
        subPeriodsValue.forEach((key, value) {
          subPeriods[key.toString()] = value;
          debugPrint('📅 [FIREBASE]   - Antar Dasha: $key');
        });

        for (final antarEntry in subPeriods.entries) {
          final String antarDashaLord = antarEntry.key;
          final dynamic periodValue = antarEntry.value;

          if (periodValue is! Map) {
            debugPrint('❌ [FIREBASE] Period for $mahaDashaLord - $antarDashaLord is not a Map');
            continue;
          }

          // Convert period to String key map
          final Map<String, dynamic> period = {};
          periodValue.forEach((key, value) {
            period[key.toString()] = value;
          });

          final start = _parseDate(period['start_time']);
          final end = _parseDate(period['end_time']);

          debugPrint('🔍 [FIREBASE] Checking period: $mahaDashaLord - $antarDashaLord');
          debugPrint('📅 [FIREBASE]   Start: $start, End: $end');
          debugPrint('📅 [FIREBASE]   Raw start_time: ${period['start_time']}, Raw end_time: ${period['end_time']}');

          if (start != null && end != null) {
            if (now.isAfter(start) && now.isBefore(end)) {
              debugPrint('✅ [FIREBASE] FOUND CURRENT DASHA: $mahaDashaLord - $antarDashaLord');
              debugPrint('📅 [FIREBASE] Current time $now is between $start and $end');
              return {
                'mahaDasha': mahaDashaLord,
                'antarDasha': antarDashaLord,
                'start': start.toIso8601String(),
                'end': end.toIso8601String(),
                'display': '$mahaDashaLord - $antarDashaLord',
                '_source': 'firebase_vimsottari',
              };
            } else {
              debugPrint('❌ [FIREBASE] Current time $now is NOT between $start and $end');
            }
          } else {
            debugPrint('❌ [FIREBASE] Invalid dates for $mahaDashaLord - $antarDashaLord');
            debugPrint('❌ [FIREBASE] Start parsed: $start, End parsed: $end');
          }
        }
      }

      debugPrint('❌ [FIREBASE] No current dasha found for current time: $now');
      return null;
    } catch (e) {
      debugPrint('❌ [FIREBASE] _parseCurrentDashaFromFirebase error: $e');
      return null;
    }
  }

  static String _parseHouse(Map<String, dynamic> planetData) {
    return (planetData['house_number'] ?? '').toString().trim();
  }

  static Map<String, dynamic>? _findAndParseMoonFromFirebase(Map<String, dynamic> data) {
    try {
      dynamic planetsExtended = data['planets_extended'];

      if (planetsExtended == null) {
        debugPrint('❌ [FIREBASE] No planets_extended data found for Moon');
        return null;
      }

      debugPrint('🌙 [FIREBASE] Starting Moon data search...');

      // Handle JSON string if stored as string
      if (planetsExtended is String) {
        planetsExtended = jsonDecode(planetsExtended);
      }

      dynamic output = planetsExtended is Map ? (planetsExtended['output'] ?? planetsExtended) : planetsExtended;

      if (output is String) {
        output = jsonDecode(output);
      }

      if (output is! Map) {
        debugPrint('❌ [FIREBASE] Planets extended output is not a Map for Moon');
        return null;
      }

      debugPrint('🌙 [FIREBASE] Output keys: ${output.keys.toList()}');

      // Convert to String key map
      final Map<String, dynamic> outputMap = {};
      output.forEach((key, value) {
        outputMap[key.toString()] = value;
      });

      // Look for Moon specifically
      final Map<String, dynamic>? moon = _findPlanetInFirebase(outputMap, 'moon');
      if (moon != null) {
        debugPrint('✅ [FIREBASE] Found Moon data!');
        debugPrint('🌙 [FIREBASE] Moon data keys: ${moon.keys.toList()}');

        // Log all Moon fields for debugging
        moon.forEach((key, value) {
          debugPrint('🌙 [FIREBASE] Moon.$key = $value');
        });

        return moon;
      } else {
        debugPrint('❌ [FIREBASE] Moon not found in planets data');
        debugPrint('❌ [FIREBASE] Available planet keys: ${outputMap.keys.toList()}');
      }

      return null;
    } catch (e) {
      debugPrint('❌ [FIREBASE] _findAndParseMoonFromFirebase error: $e');
      return null;
    }
  }
// File: dashboard_extras_service.dart (Replace existing function)
  static String _parseHousePositionFromFirebase(Map<String, dynamic> data, Map<String, dynamic>? currentDasha) {
    try {
      dynamic planetsExtended = data['planets_extended'];

      if (planetsExtended == null) {
        debugPrint('❌ [FIREBASE] No planets_extended data found in Firebase');
        return '-';
      }

      // JSON and Map parsing logic for planets_extended
      dynamic output = planetsExtended is Map ? (planetsExtended['output'] ?? planetsExtended) : planetsExtended;

      if (output is String) {
        output = jsonDecode(output);
      }

      if (output is! Map) {
        debugPrint('❌ [FIREBASE] Planets extended output is not a Map: ${output.runtimeType}');
        return '-';
      }

      final Map<String, dynamic> outputMap = {};
      output.forEach((key, value) {
        outputMap[key.toString()] = value;
      });

      // Helper to find a planet's house given the planet data map
      String getHouse(String planetName) {
        final Map<String, dynamic>? planetData = _findPlanetInFirebase(outputMap, planetName);
        return planetData != null ? _parseHouse(planetData) : '-';
      }

      // 1. Extract Dasha Lords
      final String mahaDashaLord = currentDasha?['mahaDasha'] ?? '';
      final String antarDashaLord = currentDasha?['antarDasha'] ?? '';

      // 2. Lookup Houses for Dasha Lords (Primary Logic)
      if (mahaDashaLord.isNotEmpty && antarDashaLord.isNotEmpty) {

        final String mahaDashaHouse = getHouse(mahaDashaLord);
        final String antarDashaHouse = getHouse(antarDashaLord);

        debugPrint('🏠 [FIREBASE] Maha Dasha ($mahaDashaLord) House: $mahaDashaHouse');
        debugPrint('🏠 [FIREBASE] Antar Dasha ($antarDashaLord) House: $antarDashaHouse');

        if (mahaDashaHouse != '-' || antarDashaHouse != '-') {
          debugPrint('✅ [FIREBASE] Found Dasha House Position: $mahaDashaHouse - $antarDashaHouse');
          // Return the combined Dasha house positions (e.g., "1 - 10")
          return '$mahaDashaHouse - $antarDashaHouse';
        } else {
          debugPrint('❌ [FIREBASE] Could not find house positions for both Dasha lords. Falling back.');
        }
      } else {
        debugPrint('❌ [FIREBASE] Could not parse current Dasha lords. Falling back.');
      }

      // --- Fallback Section (Retaining previous logic just in case) ---

      // 3. Fallback to Moon's House
      final Map<String, dynamic>? moon = _findPlanetInFirebase(outputMap, 'moon');
      if (moon != null) {
        final house = _parseHouse(moon);
        if (house.isNotEmpty && house != '-') {
          debugPrint('🏠 [FIREBASE] Falling back to Moon\'s house: $house');
          return house;
        }
      }

      // 4. Fallback to Ascendant
      final Map<String, dynamic>? ascendant = _findPlanetInFirebase(outputMap, 'ascendant');
      if (ascendant != null) {
        final house = _parseHouse(ascendant);
        if (house.isNotEmpty && house != '-') {
          debugPrint('🏠 [FIREBASE] Falling back to Ascendant house: $house');
          return house;
        }
      }

      debugPrint('❌ [FIREBASE] No house position found.');
      return '-';
    } catch (e) {
      debugPrint('❌ [FIREBASE] _parseHousePositionFromFirebase error: $e');
      return '-';
    }
  }

  static Map<String, dynamic>? _findPlanetInFirebase(Map<String, dynamic> planetsData, String planetName) {
    try {
      debugPrint('🔍 [FIREBASE] Searching for planet: $planetName');

      for (final entry in planetsData.entries) {
        final key = entry.key.toLowerCase();
        final value = entry.value;

        debugPrint('🔍 [FIREBASE] Checking key: $key');

        if (value is Map) {
          // Convert to String key map
          final Map<String, dynamic> planetMap = {};
          value.forEach((k, v) {
            planetMap[k.toString()] = v;
          });

          final name = _s(planetMap['localized_name'] ?? planetMap['name'] ?? key);
          debugPrint('🔍 [FIREBASE] Planet name: $name, Looking for: $planetName');

          if (name.toLowerCase().contains(planetName.toLowerCase())) {
            debugPrint('✅ [FIREBASE] Found planet $planetName: $name');
            debugPrint('🔍 [FIREBASE] Planet data keys: ${planetMap.keys.toList()}');
            return planetMap;
          }
        }
      }
      debugPrint('❌ [FIREBASE] Planet $planetName not found in Firebase data');
      debugPrint('❌ [FIREBASE] Available keys: ${planetsData.keys.toList()}');
      return null;
    } catch (e) {
      debugPrint('❌ [FIREBASE] _findPlanetInFirebase error: $e');
      return null;
    }
  }

  // Add these methods to your DashboardExtrasService class

  static Map<String, dynamic>? parseCurrentDashaAndHouse(Map<String, dynamic> extras) {
    try {
      // Parse current dasha from vimsottari data
      final Map<String, dynamic>? currentDasha = _parseCurrentDasha(extras);

      // Parse house position from planets_extended data
      final String housePosition = _parseHousePosition(extras);

      return {
        'currentDasha': currentDasha,
        'housePosition': housePosition,
      };
    } catch (e) {
      debugPrint('DashboardExtrasService.parseCurrentDashaAndHouse error: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _parseCurrentDasha(Map<String, dynamic> extras) {
    try {
      dynamic v = extras['vimsottari'] ?? extras['vimsottari_dasha'] ?? extras['vimsottariDasha'] ?? extras['dasha'];

      if (v == null) return null;

      // Handle JSON string if needed
      dynamic out = v;
      if (out is String) {
        out = jsonDecode(out);
      }

      if (out is! Map) return null;

      final now = DateTime.now().toUtc();

      // Convert to String key map
      final Map<String, dynamic> outMap = {};
      out.forEach((key, value) {
        outMap[key.toString()] = value;
      });

      // Iterate through all planetary periods to find current Maha Dasha
      for (final entry in outMap.entries) {
        final String mahaDashaLord = entry.key;
        final dynamic subPeriodsValue = entry.value;

        if (subPeriodsValue is! Map) continue;

        // Convert sub periods to String key map
        final Map<String, dynamic> subPeriods = {};
        subPeriodsValue.forEach((key, value) {
          subPeriods[key.toString()] = value;
        });

        for (final subEntry in subPeriods.entries) {
          final String antarDashaLord = subEntry.key;
          final dynamic periodValue = subEntry.value;

          if (periodValue is! Map) continue;

          // Convert period to String key map
          final Map<String, dynamic> period = {};
          periodValue.forEach((key, value) {
            period[key.toString()] = value;
          });

          final start = _parseDate(period['start_time']);
          final end = _parseDate(period['end_time']);

          if (start != null && end != null && now.isAfter(start) && now.isBefore(end)) {
            return {
              'mahaDasha': mahaDashaLord,
              'antarDasha': antarDashaLord,
              'start': start.toIso8601String(),
              'end': end.toIso8601String(),
              'display': '$mahaDashaLord - $antarDashaLord', // This is what you want to show
            };
          }
        }
      }

      return null;
    } catch (e) {
      debugPrint('DashboardExtrasService._parseCurrentDasha error: $e');
      return null;
    }
  }

  static String _parseHousePosition(Map<String, dynamic> extras) {
    try {
      // Get planets_extended data
      dynamic pe = extras['planets_extended'] ?? extras['planetsExtended'] ?? extras['planets'] ?? extras['planet_positions'];

      if (pe == null) return '-';

      dynamic out = pe is Map ? (pe['output'] ?? pe) : pe;
      out = _decodeIfJsonString(out);

      if (out is! Map) return '-';

      // Convert to String key map
      final Map<String, dynamic> outMap = {};
      out.forEach((key, value) {
        outMap[key.toString()] = value;
      });

      // Look for Moon's house position first, fallback to Ascendant
      final Map<String, dynamic>? moon = _findPlanet(outMap, 'moon');
      if (moon != null) {
        final house = _parseHouse(moon);
        if (house.isNotEmpty && house != '-') return house;
      }

      // Fallback to Ascendant's house
      final Map<String, dynamic>? ascendant = _findPlanet(outMap, 'ascendant');
      if (ascendant != null) {
        final house = _parseHouse(ascendant);
        if (house.isNotEmpty && house != '-') return house;
      }

      return '-';
    } catch (e) {
      debugPrint('DashboardExtrasService._parseHousePosition error: $e');
      return '-';
    }
  }

  static Map<String, dynamic>? _findPlanet(Map<String, dynamic> planetsData, String planetName) {
    try {
      for (final entry in planetsData.entries) {
        final key = entry.key.toLowerCase();
        final value = entry.value;

        if (value is Map) {
          // Convert to String key map
          final Map<String, dynamic> planetMap = {};
          value.forEach((k, v) {
            planetMap[k.toString()] = v;
          });

          final name = _s(planetMap['localized_name'] ?? planetMap['name'] ?? key);

          if (name.toLowerCase().contains(planetName.toLowerCase())) {
            return planetMap;
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('DashboardExtrasService._findPlanet error: $e');
      return null;
    }
  }
  // Fire-and-forget generate followed by resilient fetch (one retry on 404)
  static Future<MoonSummary?> loadMoonSummary(String profileId) async {
    try {
      // Best-effort generate
      unawaited(ApiService.generateDashboardExtras(profileId));

      // Initial fetch
      final first = await ApiService.getDashboardExtras(profileId);
      try {
        final pretty = const JsonEncoder.withIndent('  ').convert(first.data);
        debugPrint(
            'DashboardExtrasService: extras (first fetch) raw:\n$pretty');
      } catch (e) {
        debugPrint(
            'DashboardExtrasService: extras (first fetch) raw: ${first.data}');
      }
      if (first.success == true) {
        return _parseMoonSummary(first.data);
      }

      // Retry flow on "not ready" (404-ish) errors
      final err = (first.error ?? '').toLowerCase();
      final looks404 = err.contains('404') || err.contains('not found');
      if (looks404) {
        await ApiService.generateDashboardExtras(profileId);
        await Future.delayed(const Duration(seconds: 2));
        final second = await ApiService.getDashboardExtras(profileId);
        try {
          final pretty2 =
              const JsonEncoder.withIndent('  ').convert(second.data);
          debugPrint(
              'DashboardExtrasService: extras (retry fetch) raw:\n$pretty2');
        } catch (e) {
          debugPrint(
              'DashboardExtrasService: extras (retry fetch) raw: ${second.data}');
        }
        if (second.success == true) return _parseMoonSummary(second.data);
      }
      return null;
    } catch (e) {
      debugPrint('DashboardExtrasService.loadMoonSummary error: $e');
      return null;
    }
  }

  // ---------------------- Parsing helpers ----------------------

  static void debugMoonData(Map<String, dynamic>? moonData) {
    if (moonData == null) {
      debugPrint('❌ MOON DEBUG: Moon data is null');
      return;
    }

    debugPrint('✅ MOON DEBUG: Moon data keys: ${moonData.keys.toList()}');

    // Log all relevant fields
    final fields = [
      'zodiac_sign_name', 'sign', 'current_sign', 'rashi',
      'nakshatra_name', 'nakshatra', 'nakshatra_pada', 'pada'
    ];

    for (final field in fields) {
      if (moonData.containsKey(field)) {
        debugPrint('📋 MOON DEBUG: $field = ${moonData[field]}');
      }
    }

    // Also check nested structures
    if (moonData.containsKey('zodiac_sign')) {
      debugPrint('📋 MOON DEBUG: zodiac_sign = ${moonData['zodiac_sign']}');
    }
    if (moonData.containsKey('nakshatra') && moonData['nakshatra'] is Map) {
      debugPrint('📋 MOON DEBUG: nakshatra object = ${moonData['nakshatra']}');
    }
  }

  static MoonSummary? _parseMoonSummary(dynamic payload) {
    try {
      final Map<String, dynamic> root =
      (payload is Map<String, dynamic>) ? payload : <String, dynamic>{};
      final Map<String, dynamic> extras = (root['extras'] is Map)
          ? Map<String, dynamic>.from(root['extras'] as Map)
          : root;

      final Map<String, dynamic>? moon = _findMoon(extras);

      // DEBUG: See what we actually found
      debugMoonData(moon);

      final String moonSign = _parseMoonSign(moon);
      final String nakshatra = _parseNakshatra(moon);
      final String rulingPlanet = _parseSignLord(moon);
      final String subPlanet = _parseSignLord(moon);
      final String house = _parseHouse(moon!);
      final String retro = _parseRetro(moon);

      final String? currentDasa = _parseCurrentDasa(extras);

      // DEBUG: Log the parsed values
      debugPrint('🎯 PARSED VALUES:');
      debugPrint('🎯 Moon Sign: $moonSign');
      debugPrint('🎯 Nakshatra: $nakshatra');
      debugPrint('🎯 Ruling Planet: $rulingPlanet');
      debugPrint('🎯 House: $house');
      debugPrint('🎯 Retrograde: $retro');
      debugPrint('🎯 Current Dasa: $currentDasa');

      return MoonSummary(
        moonSign: moonSign,
        nakshatra: nakshatra,
        rulingPlanet: rulingPlanet,
        subPlanet: subPlanet,
        house: house,
        retrograde: retro.isEmpty ? 'No' : retro,
        currentDasa: currentDasa,
      );
    } catch (e) {
      debugPrint('❌ DashboardExtrasService._parseMoonSummary error: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _findMoon(Map<String, dynamic> extras) {
    // Accept multiple shapes and JSON-stringified payloads under planets_extended.output
    dynamic planetsBlock = extras['planets_extended'] ??
        extras['planetsExtended'] ??
        extras['planets'] ??
        extras['planet_positions'] ??
        extras['output'];

    // unwrap 'output' when present
    dynamic out = planetsBlock is Map
        ? (planetsBlock['output'] ?? planetsBlock)
        : planetsBlock;

    // decode JSON string if necessary
    try {
      if (out is String) {
        final s = out.trim();
        if (s.isNotEmpty && (s.startsWith('{') || s.startsWith('['))) {
          out = jsonDecode(s);
        }
      }
    } catch (_) {}

    List<dynamic> planets = [];
    if (out is List) {
      planets = out;
    } else if (out is Map) {
      if (out['planets'] is List) {
        planets = out['planets'] as List;
      } else {
        // map-of-planets keyed by planet names
        planets = out.values.whereType<Map>().toList();
      }
    }

    for (final p in planets) {
      if (p is Map) {
        final name = ((p['name'] ?? p['planet'] ?? p['body'] ?? '') as Object)
            .toString()
            .toLowerCase();
        if (name == 'moon') {
          return Map<String, dynamic>.from(p);
        }
      }
    }
    return null;
  }

  static String _s(dynamic v) => (v ?? '').toString();

  static String _parseMoonSign(Map<String, dynamic>? p) {
    if (p == null) return '';

    // FIRST priority: zodiac_sign_name (from your Firebase data)
    final zodiacSignName = _s(p['zodiac_sign_name']);
    if (zodiacSignName.isNotEmpty && zodiacSignName != 'unknown') {
      debugPrint('✅ Using zodiac_sign_name: $zodiacSignName');
      return zodiacSignName;
    }

    // SECOND priority: current_sign (also from your Firebase data)
    final currentSign = _s(p['current_sign']);
    if (currentSign.isNotEmpty && currentSign != 'unknown') {
      debugPrint('✅ Using current_sign: $currentSign');
      return currentSign;
    }

    // Rest of your existing fallback logic...
    return '';
  }

  static String _parseNakshatra(Map<String, dynamic>? p) {
    if (p == null) return '';

    // FIRST priority: nakshatra_name (from your Firebase data)
    String n = _s(p['nakshatra_name']);
    if (n.isNotEmpty && n != 'unknown') {
      debugPrint('✅ Using nakshatra_name: $n');
    } else {
      // Fallback
      n = _s(p['nakshatra']);
    }

    String pada = _s(p['nakshatra_pada'] ?? p['pada']);

    if (n.isEmpty) return '';
    return pada.isEmpty ? n : n;
  }

  static String _parseSignLord(Map<String, dynamic>? p) {
    if (p == null) return '';
    // direct fields
    final direct = _s(p['zodiac_sign_lord'] ??
        p['sign_lord'] ??
        p['rashi_lord'] ??
        p['sign_lord_name']);
    if (direct.isNotEmpty) return direct;
    // nested under sign info
    final zs = p['zodiac_sign'] ?? p['sign_info'] ?? p['zodiac'];
    if (zs is Map) {
      final lord = _s(zs['lord'] ?? zs['ruler'] ?? zs['owner']);
      if (lord.isNotEmpty) return lord;
    }
    return '';
  }


  static String _parseRetro(Map<String, dynamic>? p) {
    if (p == null) return '';
    final r = p['retrograde'] ?? p['is_retrograde'] ?? p['retro'];
    if (r is bool) return r ? 'Yes' : 'No';
    if (r is num) return r != 0 ? 'Yes' : 'No';
    if (r is String) {
      final s = r.toLowerCase();
      if (s == 'true' || s == 'yes' || s == 'y') return 'Yes';
      if (s == 'false' || s == 'no' || s == 'n') return 'No';
    }
    return 'No';
  }

  static String? _parseCurrentDasa(Map<String, dynamic> extras) {
    try {
      final v = extras['vimsottari'] ??
          extras['vimsottari_dasha'] ??
          extras['vimsottariDasha'] ??
          extras['dasha'];

      if (v is! Map) return null;

      List maha = v['maha_dasas'] ??
          v['mahadashas'] ??
          v['mahaDashas'] ??
          v['mahadasha'] ??
          [];

      if (maha is! List || maha.isEmpty) return null;

      DateTime now = DateTime.now().toUtc();
      Map<String, dynamic>? current;

      for (final m in maha) {
        if (m is Map) {
          final start = _parseDate(m['start'] ?? m['start_date'] ?? m['from']);
          final end = _parseDate(m['end'] ?? m['end_date'] ?? m['to']);
          if (start != null &&
              end != null &&
              now.isAfter(start) &&
              now.isBefore(end)) {
            current = Map<String, dynamic>.from(m);
            break;
          }
        }
      }
      current ??= (maha.first is Map
          ? Map<String, dynamic>.from(maha.first as Map)
          : null);
      if (current == null) return null;

      final planet =
          _s(current['planet'] ?? current['lord'] ?? current['name']);
      final startS =
          _s(current['start'] ?? current['start_date'] ?? current['from']);
      final endS = _s(current['end'] ?? current['end_date'] ?? current['to']);
      if (planet.isEmpty) return null;
      return '$planet ($startS → $endS)';
    } catch (_) {
      return null;
    }
  }

  static DateTime? _parseDate(dynamic v) {
    try {
      if (v == null) return null;
      if (v is DateTime) return v.toUtc();
      final s = v.toString();
      if (s.isEmpty) return null;
      return DateTime.tryParse(s)?.toUtc();
    } catch (_) {
      return null;
    }
  }

  // ---------------------- NEW: Full extras loader & parsers ----------------------

  /// Fire-and-forget generate, then fetch extras and return a fully parsed structure:
  /// {
  ///   'moonSummary': MoonSummary,
  ///   'planets': List<Map<String,String>> (Planet | Sign | Sign Lord | House | Retrograde | Nakshatra),
  ///   'activeDasha': {
  ///       'maha': { 'name': ..., 'start': ..., 'end': ... },
  ///       'antar': { 'name': ..., 'start': ..., 'end': ... }  // optional
  ///   }
  /// }
  ///
  /// All fields are safe for UI (use '-' when missing). Also prints parsed values to console.
  static Future<Map<String, dynamic>?> loadExtrasFull(String profileId) async {
    try {
      // Best-effort generate
      unawaited(ApiService.generateDashboardExtras(profileId));

      // Fetch
      final resp = await ApiService.getDashboardExtras(profileId);
      if (resp.success != true || resp.data == null) {
        // Retry once if looks like 404/not-ready
        final err = (resp.error ?? '').toLowerCase();
        final looks404 = err.contains('404') || err.contains('not found');
        if (looks404) {
          await ApiService.generateDashboardExtras(profileId);
          await Future.delayed(const Duration(seconds: 2));
          final resp2 = await ApiService.getDashboardExtras(profileId);
          if (resp2.success != true || resp2.data == null) return null;
          return _parseExtrasFull(resp2.data);
        }
        return null;
      }
      return _parseExtrasFull(resp.data);
    } catch (e) {
      debugPrint('DashboardExtrasService.loadExtrasFull error: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _parseExtrasFull(dynamic payload) {
    try {
      // Pretty-print raw for debugging
      try {
        final pretty = const JsonEncoder.withIndent('  ').convert(payload);
        debugPrint('DashboardExtrasService: extras (full) raw:\n$pretty');
      } catch (_) {
        debugPrint('DashboardExtrasService: extras (full) raw: $payload');
      }

      final Map<String, dynamic> root =
          (payload is Map<String, dynamic>) ? payload : <String, dynamic>{};
      // unwrap { extras: {...} } or return as-is
      final Map<String, dynamic> extras = (root['extras'] is Map)
          ? Map<String, dynamic>.from(root['extras'] as Map)
          : root;

      // Build Moon summary (fallback safe defaults)
      final moonSummary = _parseMoonSummary(extras) ??
          const MoonSummary(
            moonSign: '-',
            nakshatra: '-',
            rulingPlanet: '-',
            subPlanet: '-',
            house: '-',
            retrograde: 'No',
          );

      // Build planets table rows
      final planets = _parsePlanetsTable(extras);

      // Build active dasha from vimsottari.output
      final activeDasha = _parseActiveDashaFromVimsottari(extras);

      // Debug prints of parsed values
      debugPrint('Parsed MoonSummary => $moonSummary');
      debugPrint(
          'Parsed Planets rows (${planets.length}) => ${jsonEncode(planets)}');
      debugPrint('Parsed Active Dasha => ${jsonEncode(activeDasha)}');

      return {
        'moonSummary': moonSummary,
        'planets': planets,
        'activeDasha': activeDasha,
      };
    } catch (e) {
      debugPrint('DashboardExtrasService._parseExtrasFull error: $e');
      return null;
    }
  }

  static Map<String, dynamic> _asMapDyn(dynamic v) {
    return v is Map ? Map<String, dynamic>.from(v as Map) : <String, dynamic>{};
  }

  static dynamic _decodeIfJsonString(dynamic v) {
    try {
      if (v is String) {
        final s = v.trim();
        if (s.isNotEmpty && (s.startsWith('{') || s.startsWith('['))) {
          return jsonDecode(s);
        }
      }
    } catch (_) {}
    return v;
  }

  static List<Map<String, String>> _parsePlanetsTable(
      Map<String, dynamic> extras) {
    final List<Map<String, String>> rows = [];

    // planets_extended may be an object with 'output' (map or json string) or be already the map
    dynamic pe = extras['planets_extended'] ??
        extras['planetsExtended'] ??
        extras['planets'] ??
        extras['planet_positions'];

    if (pe == null && extras['output'] is Map) {
      // sometimes backend may flatten under 'output'
      pe = extras['output'];
    }

    dynamic out = pe is Map ? (pe['output'] ?? pe) : pe;
    out = _decodeIfJsonString(out);

    List<dynamic> planetsList = [];
    if (out is Map) {
      // If it's a keyed map of planets (e.g., {'Sun': {...}, 'Moon': {...}})
      // collect all map values that look like planet entries.
      if (out['planets'] is List) {
        planetsList = out['planets'] as List;
      } else {
        for (final v in out.values) {
          if (v is Map) planetsList.add(v);
        }
      }
    } else if (out is List) {
      planetsList = out;
    }

    for (final p in planetsList) {
      if (p is! Map) continue;
      final mp = Map<String, dynamic>.from(p);

      final planetName = _s(
        mp['name'] ?? mp['planet'] ?? mp['body'] ?? mp['id'] ?? '',
      );
      if (planetName.isEmpty) continue;

      // Reuse robust helpers
      final sign = _parseMoonSign(mp);
      final lord = _parseSignLord(mp);
      final house = _parseHouse(mp);
      final retro = _parseRetro(mp);
      final nak = _parseNakshatra(mp);

      rows.add({
        'planet': planetName,
        'sign': sign.isEmpty ? '-' : sign,
        'signLord': lord.isEmpty ? '-' : lord,
        'house': house.isEmpty ? '-' : house,
        'retrograde': retro.isEmpty ? 'No' : retro,
        'nakshatra': nak.isEmpty ? '-' : nak,
      });
    }

    // Sort rows by a conventional order if present; otherwise keep as-is
    const order = [
      'Sun',
      'Moon',
      'Mars',
      'Mercury',
      'Jupiter',
      'Venus',
      'Saturn',
      'Rahu',
      'Ketu'
    ];
    rows.sort((a, b) {
      final ai = order.indexOf(a['planet'] ?? '');
      final bi = order.indexOf(b['planet'] ?? '');
      if (ai == -1 && bi == -1)
        return (a['planet'] ?? '').compareTo(b['planet'] ?? '');
      if (ai == -1) return 1;
      if (bi == -1) return -1;
      return ai.compareTo(bi);
    });

    return rows;
  }

  static Map<String, dynamic>? _parseActiveDashaFromVimsottari(
      Map<String, dynamic> extras) {
    try {
      dynamic v = extras['vimsottari'] ??
          extras['vimsottari_dasha'] ??
          extras['vimsottariDasha'] ??
          extras['dasha'];

      if (v == null) return null;

      dynamic out = v is Map ? (v['output'] ?? v) : v;
      out = _decodeIfJsonString(out);
      if (out is! Map) return null;

      // Try to locate the maha dasha list under common keys
      List<dynamic> maha = const [];
      for (final key in const [
        'maha_dasas',
        'maha_dashas',
        'mahadashas',
        'mahaDashas',
        'maha',
      ]) {
        if (out[key] is List) {
          maha = out[key] as List;
          break;
        }
      }
      // Fallback: scan values to find first list of maps with 'start_time' fields
      if (maha.isEmpty) {
        for (final v in out.values) {
          if (v is List && v.isNotEmpty && v.first is Map) {
            final m = v.first as Map;
            if (m.containsKey('start_time') ||
                m.containsKey('start') ||
                m.containsKey('from')) {
              maha = v;
              break;
            }
          }
        }
      }
      if (maha.isEmpty) return null;

      final now = DateTime.now().toUtc();
      Map<String, dynamic>? currentMaha;

      for (final m in maha) {
        if (m is! Map) continue;
        final mm = Map<String, dynamic>.from(m);
        final start = _parseDate(mm['start_time'] ?? mm['start'] ?? mm['from']);
        final end = _parseDate(mm['end_time'] ?? mm['end'] ?? mm['to']);
        if (start != null &&
            end != null &&
            !now.isBefore(start) &&
            !now.isAfter(end)) {
          currentMaha = mm;
          break;
        }
      }
      currentMaha ??= (maha.first is Map
          ? Map<String, dynamic>.from(maha.first as Map)
          : null);
      if (currentMaha == null) return null;

      final mahaName = _s(
          currentMaha['name'] ?? currentMaha['planet'] ?? currentMaha['lord']);
      final mahaStart = _s(currentMaha['start_time'] ??
          currentMaha['start'] ??
          currentMaha['from']);
      final mahaEnd = _s(
          currentMaha['end_time'] ?? currentMaha['end'] ?? currentMaha['to']);

      // Find current antar dasha inside current maha (common keys)
      List<dynamic> antars = const [];
      for (final key in const [
        'antar_dasas',
        'antar_dashas',
        'antardashas',
        'antarDashas',
        'bhuktis',
        'antar'
      ]) {
        if (currentMaha[key] is List) {
          antars = currentMaha[key] as List;
          break;
        }
      }

      Map<String, dynamic>? currentAntar;
      if (antars.isNotEmpty) {
        for (final a in antars) {
          if (a is! Map) continue;
          final am = Map<String, dynamic>.from(a);
          final s = _parseDate(am['start_time'] ?? am['start'] ?? am['from']);
          final e = _parseDate(am['end_time'] ?? am['end'] ?? am['to']);
          if (s != null && e != null && !now.isBefore(s) && !now.isAfter(e)) {
            currentAntar = am;
            break;
          }
        }
        currentAntar ??= (antars.first is Map
            ? Map<String, dynamic>.from(antars.first as Map)
            : null);
      }

      final antarName = currentAntar == null
          ? null
          : _s(currentAntar['name'] ??
              currentAntar['planet'] ??
              currentAntar['lord']);
      final antarStart = currentAntar == null
          ? null
          : _s(currentAntar['start_time'] ??
              currentAntar['start'] ??
              currentAntar['from']);
      final antarEnd = currentAntar == null
          ? null
          : _s(currentAntar['end_time'] ??
              currentAntar['end'] ??
              currentAntar['to']);

      return {
        'maha': {
          'name': mahaName.isEmpty ? '-' : mahaName,
          'start': mahaStart.isEmpty ? '-' : mahaStart,
          'end': mahaEnd.isEmpty ? '-' : mahaEnd,
        },
        if (antarName != null)
          'antar': {
            'name': antarName.isEmpty ? '-' : antarName,
            'start': (antarStart ?? '').isEmpty ? '-' : antarStart,
            'end': (antarEnd ?? '').isEmpty ? '-' : antarEnd,
          },
      };
    } catch (e) {
      debugPrint(
          'DashboardExtrasService._parseActiveDashaFromVimsottari error: $e');
      return null;
    }
  }

  // ---------------------- NEW: Deterministic mapper from ExtendedDashboardData ----------------------
  /// Build a MoonSummary from ExtendedDashboardData, prioritizing actual API values.
  /// - Maps:
  ///   - ExtendedDashboardData.moonSignName -> moonSign
  ///   - ExtendedDashboardData.nakshatra -> nakshatra (name only; no pada suffix)
  ///   - ExtendedDashboardData.rulingPlanet -> rulingPlanet
  ///   - ExtendedDashboardData.moonHouse -> house
  /// - Retrograde: Use provided retrograde flag if available, else fallback.retrograde, else "No"
  /// - currentDasa: pass-through if provided, else fallback.currentDasa
  static MoonSummary fromExtended(
    ExtendedDashboardData ed, {
    MoonSummary? fallback,
    String? retrograde,
    String? currentDasa,
  }) {
    String _pick(String? a, String? b) {
      final s = (a ?? '').trim();
      if (s.isNotEmpty) return s;
      final f = (b ?? '').trim();
      return f;
    }

    final moonSign = _pick(ed.moonSignName, fallback?.moonSign);
    final nakshatra = _pick(ed.nakshatra, fallback?.nakshatra); // name only
    final rulingPlanet = _pick(ed.rulingPlanet, fallback?.rulingPlanet);
    final subPlanet = _pick(ed.subPlanet, fallback?.subPlanet);
    final house = _pick(ed.moonHouse, fallback?.house);

    final retro = (retrograde != null && retrograde.trim().isNotEmpty)
        ? retrograde.trim()
        : ((fallback?.retrograde ?? 'No').trim());

    final cd = (currentDasa != null && currentDasa.trim().isNotEmpty)
        ? currentDasa.trim()
        : (fallback?.currentDasa);

    return MoonSummary(
      moonSign: moonSign,
      nakshatra: nakshatra,
      rulingPlanet: rulingPlanet,
      subPlanet: subPlanet,
      house: house,
      retrograde: retro.isEmpty ? 'No' : retro,
      currentDasa: cd,
    );
  }
}
