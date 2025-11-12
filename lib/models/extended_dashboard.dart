import 'dart:convert';

class ExtendedDashboardData {
  final String? moonSignName;
  final int? moonSignNumber;
  final String?
      moonHouse; // House position of Moon (as string to preserve formats)
  final String? rulingPlanet;
  final String? subPlanet;

  final String? sunSignName;
  final int? sunSignNumber;

  final String? ascendantName;
  final int? ascendantNumber;

  final String? nakshatra;
  final String? pada;

  final String? currentDasha;
  final String? currentAntardasha;

  // Optional extras frequently provided by APIs
  final String? tithi;
  final String? yoga;
  final Map<String, dynamic>? raw; // keep original payload for debugging

  const ExtendedDashboardData({
    this.moonSignName,
    this.moonSignNumber,
    this.moonHouse,
    this.rulingPlanet,
    this.subPlanet,
    this.sunSignName,
    this.sunSignNumber,
    this.ascendantName,
    this.ascendantNumber,
    this.nakshatra,
    this.pada,
    this.currentDasha,
    this.currentAntardasha,
    this.tithi,
    this.yoga,
    this.raw,
  });

  static String? _str(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static int? _int(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static Map<String, dynamic> _asMap(dynamic v) {
    return v is Map<String, dynamic> ? v : <String, dynamic>{};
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

  // removed duplicate _decodeIfJsonString

  static Map<String, dynamic>? _findMoonNode(Map<String, dynamic> src) {
    // Common shapes: { moon: {...} } or planets list/map keyed entries
    final moon = src['moon'] ?? src['Moon'] ?? src['chandra'] ?? src['Chandra'];
    if (moon is Map) return Map<String, dynamic>.from(moon);

    // planets_extended can contain an 'output' key which may be a JSON string
    dynamic planetsBlock = src['planets_extended'] ??
        src['planetsExtended'] ??
        src['planets'] ??
        src['planet_positions'] ??
        src['output'];

    dynamic out = planetsBlock is Map
        ? (planetsBlock['output'] ?? planetsBlock)
        : planetsBlock;
    out = _decodeIfJsonString(out);

    // Direct key lookup for map-of-planets (e.g., { "Moon": {...} })
    if (out is Map) {
      final byKey = out['Moon'] ?? out['moon'] ?? out['MOON'];
      if (byKey is Map) return Map<String, dynamic>.from(byKey);
    }

    if (out is List) {
      for (final p in out) {
        if (p is Map) {
          final n = _str(p['name'] ?? p['planet'] ?? p['body'])?.toLowerCase();
          if (n == 'moon') return Map<String, dynamic>.from(p);
        }
      }
    } else if (out is Map) {
      // map-of-planets keyed by names (e.g., { 'Moon': {...}, 'Sun': {...} })
      for (final v in out.values) {
        if (v is Map) {
          final n = _str(v['name'] ?? v['planet'] ?? v['body'])?.toLowerCase();
          if (n == 'moon') return Map<String, dynamic>.from(v);
        }
      }
      // sometimes the map is under 'planets' key
      if (out['planets'] is List) {
        for (final p in (out['planets'] as List)) {
          if (p is Map) {
            final n =
                _str(p['name'] ?? p['planet'] ?? p['body'])?.toLowerCase();
            if (n == 'moon') return Map<String, dynamic>.from(p);
          }
        }
      }
    }
    return null;
  }

  // Try to locate Ascendant/Lagna node similar to _findMoonNode
  static Map<String, dynamic>? _findAscendantNode(Map<String, dynamic> src) {
    // Common explicit nodes
    final ascExplicit = src['ascendant'] ??
        src['Ascendant'] ??
        src['lagna'] ??
        src['Lagna'] ??
        src['asc'];
    if (ascExplicit is Map) return Map<String, dynamic>.from(ascExplicit);

    // planets_extended/output can also contain a record for Ascendant
    dynamic planetsBlock = src['planets_extended'] ??
        src['planetsExtended'] ??
        src['planets'] ??
        src['planet_positions'] ??
        src['output'];

    dynamic out = planetsBlock is Map
        ? (planetsBlock['output'] ?? planetsBlock)
        : planetsBlock;
    out = _decodeIfJsonString(out);

    // Direct keyed lookup for 'Ascendant'
    if (out is Map) {
      final byKey =
          out['Ascendant'] ?? out['ascendant'] ?? out['ASC'] ?? out['Asc'];
      if (byKey is Map) return Map<String, dynamic>.from(byKey);
    }

    // Scan list or map-of-planets values
    List<dynamic> arr = [];
    if (out is List) {
      arr = out;
    } else if (out is Map) {
      arr = out['planets'] is List
          ? (out['planets'] as List)
          : out.values.whereType<Map>().toList();
    }

    for (final p in arr) {
      if (p is Map) {
        final n = _str(p['name'] ?? p['planet'] ?? p['body'])?.toLowerCase();
        if (n == 'ascendant' || n == 'asc' || n == 'lagna' || n == 'rising') {
          return Map<String, dynamic>.from(p);
        }
      }
    }
    return null;
  }

  // Derive ascendant info from houses when available (house 1 sign name/number)
  static Map<String, dynamic>? _ascendantFromHouses(Map<String, dynamic> src) {
    dynamic houses = src['houses'] ??
        src['house_positions'] ??
        src['bhavas'] ??
        src['Houses'];
    if (houses == null) return null;

    Map<String, dynamic>? house1;

    if (houses is List) {
      for (final h in houses) {
        if (h is Map) {
          final hm = Map<String, dynamic>.from(h);
          final numVal = _int(
              hm['number'] ?? hm['house'] ?? hm['house_number'] ?? hm['index']);
          final name = _str(hm['name'])?.toLowerCase();
          if (numVal == 1 ||
              name == 'ascendant' ||
              name == 'lagna' ||
              name == 'rising') {
            house1 = hm;
            break;
          }
        }
      }
    } else if (houses is Map) {
      // common keys for first house
      final h1 = houses['1'] ??
          houses['house_1'] ??
          houses['ascendant'] ??
          houses['lagna'];
      if (h1 is Map) house1 = Map<String, dynamic>.from(h1);
    }

    if (house1 == null) return null;

    // Normalize shape so _signName/_signNumber can read it:
    // Ensure a nested 'zodiac_sign' map when possible
    if (house1['zodiac_sign'] is Map) {
      return house1;
    }

    final signName = _str(house1['zodiac_sign_name'] ??
        house1['sign_name'] ??
        house1['rasi'] ??
        house1['zodiac']);
    final signNumber = _int(house1['zodiac_sign_number'] ??
        house1['sign_number'] ??
        house1['rasi_number']);

    final out = Map<String, dynamic>.from(house1);
    out['zodiac_sign'] = {
      'name': signName,
      'sign_name': signName,
      'rasi': signName,
      'number': signNumber,
      'sign_number': signNumber,
      'rasi_number': signNumber,
    };
    return out;
  }

  static String? _signName(dynamic node) {
    if (node is! Map) return null;
    final direct = _str(node['zodiac_sign_name'] ??
        node['sign_name'] ??
        node['sign'] ??
        node['rasi'] ??
        node['zodiac']);
    if (direct != null && direct.isNotEmpty) return direct;
    // Nested object form: { zodiac_sign: { name: 'Aquarius', number: 11, lord: 'Saturn' } }
    final zs = node['zodiac_sign'] ?? node['sign_info'] ?? node['zodiac'];
    if (zs is Map) {
      return _str(zs['name'] ?? zs['sign_name'] ?? zs['rasi']);
    }
    return null;
  }

  static int? _signNumber(dynamic node) {
    if (node is! Map) return null;
    return _int(node['zodiac_sign_number'] ??
        node['sign_number'] ??
        node['sign_no'] ??
        node['rasi_no'] ??
        node['rasi_number']);
  }

  static String? _nakshatraName(dynamic node) {
    if (node is! Map) return null;
    final direct = _str(node['nakshatra_name'] ?? node['nakshatra']);
    if (direct != null && direct.isNotEmpty) return direct;
    // Nested: nakshatra: { name: 'Satabisha', pada: 1 }
    final n = node['nakshatra'];
    if (n is Map) {
      return _str(n['name']);
    }
    return null;
  }

  static String? _nakshatraPada(dynamic node) {
    if (node is! Map) return null;
    final p = node['nakshatra_pada'] ?? node['pada'];
    final s = _str(p);
    if (s != null && s.isNotEmpty) return s;
    final n = node['nakshatra'];
    if (n is Map) {
      return _str(n['pada'] ?? n['quarter']);
    }
    return null;
  }

  static String? _signLord(dynamic node) {
    if (node is! Map) return null;
    final direct = _str(node['zodiac_sign_lord'] ??
        node['sign_lord'] ??
        node['rashi_lord'] ??
        node['sign_lord_name']);
    if (direct != null && direct.isNotEmpty) return direct;
    final zs = node['zodiac_sign'] ?? node['sign_info'] ?? node['zodiac'];
    if (zs is Map) {
      return _str(zs['lord'] ?? zs['ruler'] ?? zs['owner']);
    }
    return null;
  }

  static String? _house(dynamic node) {
    if (node is! Map) return null;
    final h = node['house'] ?? node['house_number'] ?? node['houseNo'];
    if (h is Map) {
      final n = h['number'] ?? h['no'] ?? h['index'];
      if (n is num) return n.toInt().toString();
      return _str(n);
    }
    if (h == null) return null;
    if (h is num) return h.toInt().toString();
    return _str(h);
  }

  factory ExtendedDashboardData.fromJson(Map<String, dynamic> json) {
    // Accept wrapped variants like { extras: {...} } or { data: {...} }
    final root = _asMap(json);
    final core = _asMap(root['extras'] ?? root['data'] ?? root);

    // Moon node
    final moonNode = _findMoonNode(core) ?? _asMap(core['moon']);

    // Sun node (optional)
    Map<String, dynamic>? sunNode;
    final planets = core['planets_extended'] ??
        core['planetsExtended'] ??
        core['planets'] ??
        core['planet_positions'] ??
        core['output'];
    if (planets is List) {
      for (final p in planets) {
        if (p is Map) {
          final n = _str(p['name'] ?? p['planet'] ?? p['body'])?.toLowerCase();
          if (n == 'sun') {
            sunNode = Map<String, dynamic>.from(p);
            break;
          }
        }
      }
    } else if (planets is Map) {
      for (final v in planets.values) {
        if (v is Map) {
          final n = _str(v['name'] ?? v['planet'] ?? v['body'])?.toLowerCase();
          if (n == 'sun') {
            sunNode = Map<String, dynamic>.from(v);
            break;
          }
        }
      }
    }

    // Ascendant node may be explicit, discovered in planets, or derived from house-1
    final ascNode = _findAscendantNode(core) ??
        _asMap(core['ascendant'] ?? core['lagna'] ?? core['asc']) ??
        _ascendantFromHouses(core) ??
        <String, dynamic>{};

    // Dasha structure (robust)
    String? dasha;
    String? antardasha;
    try {
      final raw = _asMap(core['vimsottari'] ??
          core['vimsottari_dasha'] ??
          core['vimsottariDasha'] ??
          core['dasha']);

      // Prefer explicit current when provided
      dynamic current = raw['current'] ?? raw['now'] ?? raw['active'];
      if (current is Map) {
        dasha = _str(current['planet'] ?? current['lord'] ?? current['name']);
        final sub =
            current['antardasha'] ?? current['sub'] ?? current['bhukti'];
        if (sub is Map) {
          antardasha = _str(sub['planet'] ?? sub['lord'] ?? sub['name']);
        } else {
          antardasha = _str(sub);
        }
      } else {
        // Fallback: compute current from output timeline (may be a JSON string)
        dynamic out = raw['output'] ?? raw;
        out = _decodeIfJsonString(out);
        if (out is Map) {
          // find maha list under common keys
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
          // fallback heuristic: scan values to find first list of maps with time fields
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
          if (maha.isNotEmpty) {
            final now = DateTime.now().toUtc();
            Map<String, dynamic>? currentMaha;
            for (final m in maha) {
              if (m is! Map) continue;
              final mm = Map<String, dynamic>.from(m);
              DateTime? s =
                  _parseDate(mm['start_time'] ?? mm['start'] ?? mm['from']);
              DateTime? e = _parseDate(mm['end_time'] ?? mm['end'] ?? mm['to']);
              if (s != null &&
                  e != null &&
                  !now.isBefore(s) &&
                  !now.isAfter(e)) {
                currentMaha = mm;
                break;
              }
            }
            currentMaha ??= (maha.first is Map
                ? Map<String, dynamic>.from(maha.first as Map)
                : null);
            if (currentMaha != null) {
              dasha = _str(currentMaha['name'] ??
                  currentMaha['planet'] ??
                  currentMaha['lord']);

              // find current antar in this maha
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
              if (antars.isNotEmpty) {
                Map<String, dynamic>? curAntar;
                for (final a in antars) {
                  if (a is! Map) continue;
                  final am = Map<String, dynamic>.from(a);
                  final s =
                      _parseDate(am['start_time'] ?? am['start'] ?? am['from']);
                  final e = _parseDate(am['end_time'] ?? am['end'] ?? am['to']);
                  if (s != null &&
                      e != null &&
                      !now.isBefore(s) &&
                      !now.isAfter(e)) {
                    curAntar = am;
                    break;
                  }
                }
                curAntar ??= (antars.first is Map
                    ? Map<String, dynamic>.from(antars.first as Map)
                    : null);
                if (curAntar != null) {
                  antardasha = _str(curAntar['name'] ??
                      curAntar['planet'] ??
                      curAntar['lord']);
                }
              }
            }
          }
        }
      }
    } catch (_) {}

    // Generic extras
    final tithi = _str(core['tithi']);
    final yoga = _str(core['yoga']);

    // Accept direct flat keys (align naming/casing with backend)
    final directMoonSignName = _str(core['moonSignName']);
    final directMoonSignNumber = _int(core['moonSignNumber']);
    final directMoonHouse = _str(core['moonHouse']);
    final directRulingPlanet = _str(core['rulingPlanet']);

    final directSunSignName = _str(core['sunSignName']);
    final directSunSignNumber = _int(core['sunSignNumber']);

    final directAscName = _str(core['ascendantName']);
    final directAscNumber = _int(core['ascendantNumber']);

    final directNakshatra = _str(core['nakshatra']);
    final directPada = _str(core['pada']);

    return ExtendedDashboardData(
      moonSignName: _signName(moonNode) ?? directMoonSignName,
      moonSignNumber: _signNumber(moonNode) ?? directMoonSignNumber,
      moonHouse: _house(moonNode) ?? directMoonHouse,
      rulingPlanet: _signLord(moonNode) ?? directRulingPlanet,
      sunSignName: _signName(sunNode) ?? directSunSignName,
      sunSignNumber: _signNumber(sunNode) ?? directSunSignNumber,
      ascendantName: _signName(ascNode) ??
          _str(
            ascNode['name'] ??
                ascNode['sign_name'] ??
                ascNode['rasi'] ??
                ascNode['ascendant'],
          ) ??
          directAscName,
      ascendantNumber: _signNumber(ascNode) ??
          _int(
            ascNode['number'] ??
                ascNode['sign_number'] ??
                ascNode['rasi_number'] ??
                ascNode['asc_no'],
          ) ??
          directAscNumber,
      nakshatra: _nakshatraName(moonNode) ?? directNakshatra,
      pada: _nakshatraPada(moonNode) ?? directPada,
      currentDasha: dasha,
      currentAntardasha: antardasha,
      tithi: tithi,
      yoga: yoga,
      raw: root,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'moonSignName': moonSignName,
      'moonSignNumber': moonSignNumber,
      'moonHouse': moonHouse,
      'rulingPlanet': rulingPlanet,
      'sunSignName': sunSignName,
      'sunSignNumber': sunSignNumber,
      'ascendantName': ascendantName,
      'ascendantNumber': ascendantNumber,
      'nakshatra': nakshatra,
      'pada': pada,
      'currentDasha': currentDasha,
      'currentAntardasha': currentAntardasha,
      'tithi': tithi,
      'yoga': yoga,
    };
  }

  @override
  String toString() {
    try {
      final pretty = const JsonEncoder.withIndent('  ').convert(toJson());
      return 'ExtendedDashboardData:\n$pretty';
    } catch (_) {
      return 'ExtendedDashboardData(moonSignName: $moonSignName, moonSignNumber: $moonSignNumber, moonHouse: $moonHouse, rulingPlanet: $rulingPlanet, sunSignName: $sunSignName, sunSignNumber: $sunSignNumber, ascendantName: $ascendantName, ascendantNumber: $ascendantNumber, nakshatra: $nakshatra, pada: $pada, currentDasha: $currentDasha, currentAntardasha: $currentAntardasha, tithi: $tithi, yoga: $yoga)';
    }
  }

  String get nakshatraWithPada {
    if ((nakshatra ?? '').isEmpty) return '-';
    if ((pada ?? '').isEmpty) return nakshatra!;
    return '$nakshatra (Pada $pada)';
  }
}
