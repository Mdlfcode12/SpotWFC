import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/utils/distance_calculator.dart';

void main() {
  group('DistanceCalculator', () {
    test('returns zero for identical coordinates', () {
      final meters = DistanceCalculator.calculateDistanceMeters(
        startLat: -7.4243,
        startLng: 109.2302,
        endLat: -7.4243,
        endLng: 109.2302,
      );
      expect(meters, closeTo(0, 0.001));
    });

    test('calculates approximate distance between Alun-Alun and Unsoed', () {
      final meters = DistanceCalculator.calculateDistanceMeters(
        startLat: -7.4243,
        startLng: 109.2302,
        endLat: -7.4059,
        endLng: 109.2478,
      );
      // Straight-line distance is ~2.8 km.
      expect(meters, inInclusiveRange(2600, 3000));
    });
  });
}
