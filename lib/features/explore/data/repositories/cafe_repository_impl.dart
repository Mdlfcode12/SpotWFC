import 'package:spot_wfc/features/explore/data/datasources/local_seed_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/data/datasources/supabase_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_repository.dart';

/// Repository implementation using Supabase when configured and falling back to
/// [LocalSeedCafeDataSource] if Supabase is unconfigured or unreachable.
class CafeRepositoryImpl implements CafeRepository {
  const CafeRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
  });

  final LocalSeedCafeDataSource localDataSource;
  final SupabaseCafeDataSource? remoteDataSource;

  @override
  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = CafeFilter.defaultRadiusMeters,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    final result = await getNearbyCafesWithStatus(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
    );
    return result.cafes;
  }

  @override
  Future<NearbyCafesResult> getNearbyCafesWithStatus({
    required double userLat,
    required double userLng,
    int radiusMeters = CafeFilter.defaultRadiusMeters,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    var usedFallback = false;
    final remote = remoteDataSource;
    if (remote != null) {
      try {
        final cafes = await remote.getNearbyCafes(
          userLat: userLat,
          userLng: userLng,
          radiusMeters: radiusMeters,
          filter: filter,
          city: city,
        );
        return NearbyCafesResult(cafes: cafes);
      } on Exception {
        usedFallback = true;
      }
    }

    final fallbackCafes = await localDataSource.getNearbyCafes(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
    );
    return NearbyCafesResult(
      cafes: fallbackCafes,
      isOfflineFallback: usedFallback,
    );
  }

  @override
  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  }) async {
    final remote = remoteDataSource;
    if (remote != null) {
      try {
        return await remote.getCafesByIds(
          ids,
          userLat: userLat,
          userLng: userLng,
        );
      } on Exception {
        // Fallback to local seed dataset for offline bookmark display.
      }
    }

    return localDataSource.getCafesByIds(
      ids,
      userLat: userLat,
      userLng: userLng,
    );
  }
}
