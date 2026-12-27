import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

/// Pure Dart immutable wrapper pairing fetched cafes with offline-fallback
/// metadata.
class NearbyCafesResult {
  const NearbyCafesResult({
    required this.cafes,
    this.isOfflineFallback = false,
  });

  final List<Cafe> cafes;
  final bool isOfflineFallback;
}

/// Pure Dart contract for reading WFC cafe spots.
abstract interface class CafeRepository {
  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 10000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  });

  Future<NearbyCafesResult> getNearbyCafesWithStatus({
    required double userLat,
    required double userLng,
    int radiusMeters = 10000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  });

  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  });
}
