import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static const LocationSettings _locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 100,
  );

  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check location permissions
  static Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission
  static Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get current position
  static Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check permissions
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position
      return await Geolocator.getCurrentPosition();
    } catch (e) {
      return null;
    }
  }

  /// Get timezone from coordinates
  static Future<String?> getTimezoneFromCoordinates(
      double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        // Extract timezone information from placemark
        // Note: geocoding package doesn't directly provide timezone,
        // but we can infer it from the country and administrative area
        final placemark = placemarks.first;

        // Simple timezone mapping based on country/region
        return _getTimezoneFromPlacemark(placemark);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Infer timezone from placemark information
  static String? _getTimezoneFromPlacemark(Placemark placemark) {
    final countryCode = placemark.isoCountryCode;
    final countryName = placemark.country;

    // Basic timezone mapping - in a real app, you'd use a more comprehensive database
    switch (countryCode) {
      case 'IN':
        return 'Asia/Kolkata'; // India
      case 'US':
        return 'America/New_York'; // Eastern US (default)
      case 'GB':
        return 'Europe/London'; // UK
      case 'AU':
        return 'Australia/Sydney'; // Australia
      case 'CA':
        return 'America/Toronto'; // Canada
      case 'DE':
        return 'Europe/Berlin'; // Germany
      case 'FR':
        return 'Europe/Paris'; // France
      case 'JP':
        return 'Asia/Tokyo'; // Japan
      case 'CN':
        return 'Asia/Shanghai'; // China
      case 'BR':
        return 'America/Sao_Paulo'; // Brazil
      case 'RU':
        return 'Europe/Moscow'; // Russia
      case 'ZA':
        return 'Africa/Johannesburg'; // South Africa
      case 'NG':
        return 'Africa/Lagos'; // Nigeria
      default:
        // Try to infer from country name
        if (countryName != null) {
          if (countryName.toLowerCase().contains('india')) {
            return 'Asia/Kolkata';
          } else if (countryName.toLowerCase().contains('united states')) {
            return 'America/New_York';
          } else if (countryName.toLowerCase().contains('canada')) {
            return 'America/Toronto';
          }
        }
        return 'UTC'; // Default fallback
    }
  }

  /// Get location and timezone information
  static Future<Map<String, dynamic>?> getLocationAndTimezone() async {
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        final timezone = await getTimezoneFromCoordinates(
          position.latitude,
          position.longitude,
        );

        return {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timezone': timezone ?? 'UTC',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
