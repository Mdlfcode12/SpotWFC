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
    int radiusMeters = 5000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    final remote = remoteDataSource;
    if (remote != null) {
      try {
        return await remote.getNearbyCafes(
          userLat: userLat,
          userLng: userLng,
          radiusMeters: radiusMeters,
          filter: filter,
          city: city,
        );
      } on Exception {
        // Fallback to local seed dataset to keep MVP usable offline.
      }
    }

    return localDataSource.getNearbyCafes(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: radiusMeters,
      filter: filter,
      city: city,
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
