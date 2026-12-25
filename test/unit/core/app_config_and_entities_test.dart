import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';

void main() {
  group('AppConfig', () {
    test('exposes MVP defaults and disables Supabase without dart-define', () {
      expect(AppConfig.appName, 'SpotWFC');
      expect(AppConfig.defaultSearchRadiusMeters, 10000);
      expect(AppConfig.isSupabaseConfigured, isFalse);
    });
  });

  group('Cafe entity & enums', () {
    const baseCafe = Cafe(
      id: 'c1',
      name: 'Praketa Kopi',
      address: 'Jl. H.R. Boenyamin No. 129',
      city: 'Purwokerto',
      minPrice: 18000,
      outletStatus: OutletStatus.banyak,
      wifiSpeed: WifiSpeed.kencang,
      noiseLevel: NoiseLevel.tenang,
      photos: ['https://example.com/a.jpg'],
      lat: -7.4083,
      lng: 109.2469,
      distanceMeters: 500,
      facilities: [FacilityType.acIndoor, FacilityType.open24h],
      openingHours: {'senin': '08:00-23:00'},
      googleMapsUrl: 'https://maps.app.goo.gl/abc',
    );

    test('supports value equality, hashCode, copyWith, and 24h flag', () {
      final clone = baseCafe.copyWith();
      expect(clone, baseCafe);
      expect(clone.hashCode, baseCafe.hashCode);
      expect(baseCafe.isOpen24Hours, isTrue);

      final renamed = baseCafe.copyWith(name: 'Praketa Hub');
      expect(renamed == baseCafe, isFalse);
      expect(renamed.name, 'Praketa Hub');
      expect(renamed.formattedDistance, '500 m');
    });

    test('parses enum values safely with fallback defaults', () {
      expect(OutletStatus.fromValue('tidak_ada'), OutletStatus.tidakAda);
      expect(OutletStatus.fromValue('invalid'), OutletStatus.terbatas);
      expect(WifiSpeed.fromValue('lemot'), WifiSpeed.lemot);
      expect(WifiSpeed.fromValue(null), WifiSpeed.standar);
      expect(NoiseLevel.fromValue('ramai'), NoiseLevel.ramai);
      expect(NoiseLevel.fromValue('invalid'), NoiseLevel.sedang);
      expect(FacilityType.fromSlug('smoking_area'), FacilityType.smokingArea);
      expect(FacilityType.fromSlug('unknown'), isNull);
    });
  });

  group('CafeFilter & UserLocation value semantics', () {
    test('supports CafeFilter copyWith, equality, hashCode, and reset', () {
      const f1 = CafeFilter(
        searchQuery: 'praketa',
        openNowOnly: true,
        outletStatus: OutletStatus.banyak,
        wifiSpeed: WifiSpeed.kencang,
        noiseLevel: NoiseLevel.tenang,
        maxPrice: 25000,
        requiredFacilities: {FacilityType.musala},
      );
      final f2 = f1.copyWith();
      expect(f2, f1);
      expect(f2.hashCode, f1.hashCode);
      expect(f1.hasAnyFilter, isTrue);
      expect(f1.activeAdvancedFilterCount, 4);

      final updated = f1.copyWith(maxPrice: null, openNowOnly: false);
      expect(updated.maxPrice, isNull);
      expect(updated.openNowOnly, isFalse);
      expect(updated.reset(), const CafeFilter());
    });

    test('supports UserLocation copyWith, equality, and hashCode', () {
      const loc = UserLocation(
        lat: -7.42,
        lng: 109.24,
        label: 'GPS Aktif',
        city: null,
        isGps: true,
        accuracyMeters: 15,
      );
      final same = loc.copyWith();
      expect(same, loc);
      expect(same.hashCode, loc.hashCode);

      final moved = loc.copyWith(
        lat: -7.41,
        isApproximate: true,
        label: 'GPS (Perkiraan)',
      );
      expect(moved == loc, isFalse);
      expect(moved.displayLabel, 'GPS (Perkiraan)');
    });
  });
}
