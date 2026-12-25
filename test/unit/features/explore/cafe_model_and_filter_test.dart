import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/features/explore/data/models/cafe_dto.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

void main() {
  group('CafeDto & Cafe', () {
    test('maps valid RPC JSON payload cleanly to Cafe entity', () {
      final dto = CafeDto.fromJson({
        'id': 'cafe-1',
        'name': 'Kopi Fokus',
        'address': 'Jl. HR Boenyamin',
        'city': 'Purwokerto',
        'google_maps_url': 'https://maps.app.goo.gl/abc',
        'min_price': 18000,
        'outlet_status': 'banyak',
        'wifi_speed': 'kencang',
        'noise_level': 'tenang',
        'photos': ['https://example.com/1.jpg', '  '],
        'lat': -7.4059,
        'lng': 109.2478,
        'distance_meters': 420.5,
        'facilities': ['ac_indoor', 'musala', 'unknown_slug'],
        'opening_hours': {'Senin': '08:00-22:00'},
      });

      final cafe = dto.toEntity();
      expect(cafe.id, 'cafe-1');
      expect(cafe.outletStatus, OutletStatus.banyak);
      expect(cafe.wifiSpeed, WifiSpeed.kencang);
      expect(cafe.noiseLevel, NoiseLevel.tenang);
      expect(cafe.photos, ['https://example.com/1.jpg']);
      expect(cafe.facilities, [FacilityType.acIndoor, FacilityType.musala]);
      expect(cafe.openingHours['senin'], '08:00-22:00');
      expect(cafe.formattedDistance, '421 m');
    });

    test('uses safe defaults on missing or invalid JSON fields', () {
      final cafe = CafeDto.fromJson({
        'id': 'cafe-2',
        'lat': 'invalid',
        'lng': null,
        'distance_meters': 1550,
      }).toEntity();

      expect(cafe.name, 'Kafe Tanpa Nama');
      expect(cafe.minPrice, 0);
      expect(cafe.outletStatus, OutletStatus.terbatas);
      expect(cafe.wifiSpeed, WifiSpeed.standar);
      expect(cafe.noiseLevel, NoiseLevel.sedang);
      expect(cafe.lat, 0);
      expect(cafe.lng, 0);
      expect(cafe.formattedDistance, '1.6 km');
    });
  });

  group('CafeFilter', () {
    test('counts active advanced filters and clears nullable fields', () {
      const initial = CafeFilter(
        outletStatus: OutletStatus.banyak,
        wifiSpeed: WifiSpeed.kencang,
        requiredFacilities: {FacilityType.acIndoor, FacilityType.musala},
      );

      expect(initial.activeAdvancedFilterCount, 4);
      expect(initial.hasAnyFilter, isTrue);

      final cleared = initial.copyWith(outletStatus: null, wifiSpeed: null);
      expect(cleared.outletStatus, isNull);
      expect(cleared.wifiSpeed, isNull);
      expect(cleared.activeAdvancedFilterCount, 2);

      final reset = cleared.reset();
      expect(reset.hasAnyFilter, isFalse);
      expect(reset.activeAdvancedFilterCount, 0);
    });
  });
}
