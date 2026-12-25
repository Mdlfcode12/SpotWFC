import 'package:spot_wfc/core/utils/distance_calculator.dart';
import 'package:spot_wfc/features/explore/data/datasources/purwokerto_seed_cafes.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

/// Offline/fallback seed datasource containing 30 real WFC cafes in Purwokerto,
/// synchronized with `supabase/seed.sql` (PRD Task #5).
///
/// Note: WFC technical attributes (outlets, Wi-Fi speed, noise, min price)
/// serve as initial estimates and can be updated via community reports.
class LocalSeedCafeDataSource {
  const LocalSeedCafeDataSource();

  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 10000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    final normalizedCity = city?.trim().toLowerCase();
    final normalizedQuery = filter.searchQuery.trim().toLowerCase();
    final maxPrice = filter.maxPrice;

    final results = <Cafe>[];
    for (final seed in purwokertoSeedCafes) {
      if (normalizedCity != null &&
          normalizedCity.isNotEmpty &&
          seed.city.toLowerCase() != normalizedCity) {
        continue;
      }

      final distance = DistanceCalculator.calculateDistanceMeters(
        startLat: userLat,
        startLng: userLng,
        endLat: seed.lat,
        endLng: seed.lng,
      );
      if (distance > radiusMeters) {
        continue;
      }

      if (filter.outletStatus != null &&
          seed.outletStatus != filter.outletStatus) {
        continue;
      }
      if (filter.wifiSpeed != null && seed.wifiSpeed != filter.wifiSpeed) {
        continue;
      }
      if (filter.noiseLevel != null && seed.noiseLevel != filter.noiseLevel) {
        continue;
      }
      if (maxPrice != null && seed.minPrice > maxPrice) {
        continue;
      }
      if (filter.requiredFacilities.isNotEmpty &&
          !filter.requiredFacilities.every(seed.facilities.contains)) {
        continue;
      }
      if (normalizedQuery.isNotEmpty) {
        final nameMatch = seed.name.toLowerCase().contains(normalizedQuery);
        final addressMatch = seed.address.toLowerCase().contains(
          normalizedQuery,
        );
        if (!nameMatch && !addressMatch) {
          continue;
        }
      }

      results.add(seed.copyWith(distanceMeters: distance));
    }

    results.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return List<Cafe>.unmodifiable(results);
  }

  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  }) async {
    if (ids.isEmpty) {
      return const [];
    }
    final idSet = ids.toSet();
    final matches = purwokertoSeedCafes
        .where((cafe) => idSet.contains(cafe.id))
        .map(
          (cafe) => cafe.copyWith(
            distanceMeters: DistanceCalculator.calculateDistanceMeters(
              startLat: userLat,
              startLng: userLng,
              endLat: cafe.lat,
              endLng: cafe.lng,
            ),
          ),
        )
        .toList();

    matches.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return List<Cafe>.unmodifiable(matches);
  }
}
