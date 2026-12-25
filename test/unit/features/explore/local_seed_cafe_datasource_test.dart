import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/features/explore/data/datasources/local_seed_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

void main() {
  const dataSource = LocalSeedCafeDataSource();
  const purwokerto = CityPresets.purwokerto;

  group('LocalSeedCafeDataSource', () {
    test('returns 30 Purwokerto cafes sorted by ascending distance', () async {
      final cafes = await dataSource.getNearbyCafes(
        userLat: purwokerto.lat,
        userLng: purwokerto.lng,
        radiusMeters: 5000,
        city: purwokerto.name,
      );

      expect(cafes.length, 30);
      final uniqueIds = cafes.map((cafe) => cafe.id).toSet();
      expect(uniqueIds.length, 30);
      for (final cafe in cafes) {
        expect(cafe.name.trim(), isNotEmpty);
        expect(cafe.address.trim(), isNotEmpty);
      }
      for (var i = 1; i < cafes.length; i++) {
        expect(
          cafes[i].distanceMeters,
          greaterThanOrEqualTo(cafes[i - 1].distanceMeters),
        );
      }
    });

    test(
      'filters by WFC metrics, max price, and required facilities',
      () async {
        final cafes = await dataSource.getNearbyCafes(
          userLat: purwokerto.lat,
          userLng: purwokerto.lng,
          radiusMeters: 5000,
          filter: const CafeFilter(
            outletStatus: OutletStatus.banyak,
            wifiSpeed: WifiSpeed.kencang,
            noiseLevel: NoiseLevel.tenang,
            maxPrice: 25000,
            requiredFacilities: {FacilityType.acIndoor, FacilityType.musala},
          ),
        );

        expect(cafes, isNotEmpty);
        for (final cafe in cafes) {
          expect(cafe.outletStatus, OutletStatus.banyak);
          expect(cafe.wifiSpeed, WifiSpeed.kencang);
          expect(cafe.noiseLevel, NoiseLevel.tenang);
          expect(cafe.minPrice, lessThanOrEqualTo(25000));
          expect(cafe.facilities, contains(FacilityType.acIndoor));
          expect(cafe.facilities, contains(FacilityType.musala));
        }
      },
    );

    test('filters by search query matching cafe name or address', () async {
      final cafes = await dataSource.getNearbyCafes(
        userLat: purwokerto.lat,
        userLng: purwokerto.lng,
        filter: const CafeFilter(searchQuery: 'sudirman'),
      );

      expect(cafes.length, 1);
      expect(cafes.first.name, "Cold 'N Brew Purwokerto (PCC)");
    });

    test('returns empty list when radius excludes all cafes', () async {
      final cafes = await dataSource.getNearbyCafes(
        userLat: CityPresets.all.last.lat, // Jakarta Selatan
        userLng: CityPresets.all.last.lng,
        radiusMeters: 5000,
      );

      expect(cafes, isEmpty);
    });
  });
}
