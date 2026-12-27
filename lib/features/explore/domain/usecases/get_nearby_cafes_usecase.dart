import 'package:spot_wfc/core/utils/opening_hours_helper.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_repository.dart';

/// Fetches nearby cafes and applies client-side time-dependent (`openNowOnly`)
/// and case-insensitive search filtering deterministically.
/// Pure Dart — must not import Flutter.
class GetNearbyCafesUseCase {
  const GetNearbyCafesUseCase(this._repository);

  final CafeRepository _repository;

  Future<List<Cafe>> call({
    required double userLat,
    required double userLng,
    int radiusMeters = CafeFilter.defaultRadiusMeters,
    CafeFilter filter = const CafeFilter(),
    String? city,
    DateTime? now,
  }) async {
    final result = await callWithStatus(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
      now: now,
    );
    return result.cafes;
  }

  Future<NearbyCafesResult> callWithStatus({
    required double userLat,
    required double userLng,
    int radiusMeters = CafeFilter.defaultRadiusMeters,
    CafeFilter filter = const CafeFilter(),
    String? city,
    DateTime? now,
  }) async {
    final result = await _repository.getNearbyCafesWithStatus(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
    );

    final referenceTime = now ?? DateTime.now();
    final normalizedQuery = filter.searchQuery.trim().toLowerCase();

    final filtered = result.cafes.where((cafe) {
      if (filter.openNowOnly &&
          !OpeningHoursHelper.isOpenNow(
            cafe.openingHours,
            now: referenceTime,
            isOpen24Hours: cafe.isOpen24Hours,
          )) {
        return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final nameMatches = cafe.name.toLowerCase().contains(normalizedQuery);
        final addressMatches = cafe.address.toLowerCase().contains(
          normalizedQuery,
        );
        if (!nameMatches && !addressMatches) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      return switch (filter.sortBy) {
        CafeSortBy.nearest => a.distanceMeters.compareTo(b.distanceMeters),
        CafeSortBy.cheapest => _compareByPrice(a, b),
        CafeSortBy.bestWfc => _compareByWfcScore(a, b),
      };
    });

    return NearbyCafesResult(
      cafes: filtered,
      isOfflineFallback: result.isOfflineFallback,
    );
  }

  static int _compareByPrice(Cafe a, Cafe b) {
    final priceOrder = a.minPrice.compareTo(b.minPrice);
    if (priceOrder != 0) {
      return priceOrder;
    }
    return a.distanceMeters.compareTo(b.distanceMeters);
  }

  static int _compareByWfcScore(Cafe a, Cafe b) {
    final scoreOrder = b.wfcScore.compareTo(a.wfcScore);
    if (scoreOrder != 0) {
      return scoreOrder;
    }
    return a.distanceMeters.compareTo(b.distanceMeters);
  }
}
