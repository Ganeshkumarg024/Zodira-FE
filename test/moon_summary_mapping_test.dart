import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dashboard/services/dashboard_extras_service.dart';
import 'package:flutter_dashboard/models/extended_dashboard.dart';

void main() {
  group('MoonSummary mapping from ExtendedDashboardData', () {
    test(
        'Acceptance case maps correctly and does not use "-" for present values',
        () {
      // Source-of-truth ExtendedDashboardData (from user-provided payload)
      final ed = ExtendedDashboardData(
        moonSignName: 'Aquarius',
        moonSignNumber: null,
        moonHouse: '1',
        rulingPlanet: 'Saturn',
        sunSignName: null,
        sunSignNumber: null,
        ascendantName: null,
        ascendantNumber: null,
        nakshatra: 'Satabisha',
        pada: '1',
        currentDasha: null,
        currentAntardasha: null,
        tithi: null,
        yoga: null,
      );

      // Transform to MoonSummary using deterministic mapper
      final summary = DashboardExtrasService.fromExtended(ed);

      // Logs/traces for debugging pipeline
      // Raw API-like payload (simulated via ed.toJson)
      // Deserialized model (pretty string)
      // Final view model (summary.toJson)
      // These prints appear in test output to prove mapping
      // Note: Printing in tests is acceptable for traceability here.
      // ignore: avoid_print
      print('RAW ExtendedDashboardData payload => ${ed.toJson()}');
      // ignore: avoid_print
      print(ed.toString());
      // ignore: avoid_print
      print('Parsed MoonSummary => ${summary.toJson()}');

      // Acceptance assertions
      expect(summary.moonSign, 'Aquarius');
      expect(summary.nakshatra, 'Satabisha'); // name only, no "(Pada x)"
      expect(summary.rulingPlanet, 'Saturn');
      expect(summary.house, '1');
      expect(summary.retrograde, 'No'); // default to "No" when not present
    });

    test(
        'Fallback behavior: preserves existing retrograde and values where Extended is null',
        () {
      final ed = ExtendedDashboardData(
        moonSignName: null,
        moonSignNumber: null,
        moonHouse: null,
        rulingPlanet: null,
        sunSignName: null,
        sunSignNumber: null,
        ascendantName: null,
        ascendantNumber: null,
        nakshatra: null,
        pada: null,
        currentDasha: null,
        currentAntardasha: null,
        tithi: null,
        yoga: null,
      );

      // Backend-provided summary that may carry retrograde and some values
      final backend = const MoonSummary(
        moonSign: 'Capricorn',
        nakshatra: 'Dhanishta',
        rulingPlanet: 'Saturn',
        subPlanet: 'Moon',
        house: '12',
        retrograde: 'Yes',
      );

      final normalized = DashboardExtrasService.fromExtended(
        ed,
        fallback: backend,
      );

      // ignore: avoid_print
      print('Fallback MoonSummary (backend) => ${backend.toJson()}');
      // ignore: avoid_print
      print('Normalized MoonSummary (fromExtended) => ${normalized.toJson()}');

      // Should pick from fallback since ed has nulls
      expect(normalized.moonSign, 'Capricorn');
      expect(normalized.nakshatra, 'Dhanishta');
      expect(normalized.rulingPlanet, 'Saturn');
      expect(normalized.house, '12');
      expect(normalized.retrograde, 'Yes');
    });
  });
}
