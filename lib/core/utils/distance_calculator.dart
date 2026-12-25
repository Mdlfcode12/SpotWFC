import 'dart:math' as math;

/// Pure Dart Haversine distance calculator for offline/local fallback queries.
abstract final class DistanceCalculator {
  static const double _earthRadiusMeters = 6371000;

  /// Returns the great-circle distance between two coordinates in meters.
  static double calculateDistanceMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    final deltaLat = _toRadians(endLat - startLat);
    final deltaLng = _toRadians(endLng - startLng);

    final startLatRad = _toRadians(startLat);
    final endLatRad = _toRadians(endLat);

    final sinHalfLat = math.sin(deltaLat / 2);
    final sinHalfLng = math.sin(deltaLng / 2);

    final a =
        (sinHalfLat * sinHalfLat) +
        math.cos(startLatRad) * math.cos(endLatRad) * (sinHalfLng * sinHalfLng);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(math.max(0, 1 - a)));

    return _earthRadiusMeters * c;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180);
}
