import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_repository.dart';
import 'package:spot_wfc/features/explore/domain/usecases/get_nearby_cafes_usecase.dart';

class _FakeCafeRepository implements CafeRepository {
  const _FakeCafeRepository(this._cafes);

  final List<Cafe> _cafes;

  @override
  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  }) async {
    return _cafes.where((c) => ids.contains(c.id)).toList();
  }

  @override
  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 5000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    return _cafes;
  }
}

void main() {
  const daytimeCafe = Cafe(
    id: '1',
    name: 'Kopi Pagi',
    address: 'Jl. Boenyamin',
    city: 'Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.41,
    lng: 109.24,
    distanceMeters: 200,
    facilities: [],
    openingHours: {'senin': '08:00-18:00'},
  );

  const alwaysOpenCafe = Cafe(
    id: '2',
    name: 'Basecamp Malam',
    address: 'Jl. Sudirman',
    city: 'Purwokerto',
    minPrice: 20000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.42,
    lng: 109.23,
    distanceMeters: 400,
    facilities: [FacilityType.open24h],
    openingHours: {'senin': '00:00-24:00'},
  );

  const useCase = GetNearbyCafesUseCase(
    _FakeCafeRepository([daytimeCafe, alwaysOpenCafe]),
  );

  test('filters out closed cafes when openNowOnly is enabled', () async {
    final result = await useCase(
      userLat: -7.42,
      userLng: 109.23,
      filter: const CafeFilter(openNowOnly: true),
      now: DateTime(2026, 12, 21, 21, 0), // Monday 21:00
    );

    expect(result.map((c) => c.id), ['2']);
  });

  test('filters case-insensitively by search query', () async {
    final result = await useCase(
      userLat: -7.42,
      userLng: 109.23,
      filter: const CafeFilter(searchQuery: 'BOENYAMIN'),
      now: DateTime(2026, 12, 21, 10, 0),
    );

    expect(result.map((c) => c.id), ['1']);
  });
}
