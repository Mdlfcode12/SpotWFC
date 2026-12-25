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
    int radiusMeters = 5000,
    CafeFilter filter = const CafeFilter(),
    String? city,
    DateTime? now,
  }) async {
    final cafes = await _repository.getNearbyCafes(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
    );

    final referenceTime = now ?? DateTime.now();
    final normalizedQuery = filter.searchQuery.trim().toLowerCase();

    return cafes.where((cafe) {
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
  }
}
