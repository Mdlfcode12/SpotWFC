import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/features/explore/data/datasources/local_seed_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/data/datasources/supabase_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_repository_impl.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

class _FailingSupabaseCafeDataSource implements SupabaseCafeDataSource {
  @override
  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  }) async {
    throw Exception('Network unavailable');
  }

  @override
  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 5000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    throw Exception('Network unavailable');
  }
}

void main() {
  test(
    'falls back to local seed datasource when remote throws exception',
    () async {
      final repo = CafeRepositoryImpl(
        localDataSource: const LocalSeedCafeDataSource(),
        remoteDataSource: _FailingSupabaseCafeDataSource(),
      );

      final nearby = await repo.getNearbyCafes(
        userLat: CityPresets.purwokerto.lat,
        userLng: CityPresets.purwokerto.lng,
        radiusMeters: 10000,
        city: 'Purwokerto',
      );
      expect(nearby.length, 30);

      final byId = await repo.getCafesByIds(
        const ['10000000-0000-4000-8000-000000000001'],
        userLat: CityPresets.purwokerto.lat,
        userLng: CityPresets.purwokerto.lng,
      );
      expect(byId.length, 1);
      expect(byId.first.name, 'Praketa Kopi');
    },
  );
}
