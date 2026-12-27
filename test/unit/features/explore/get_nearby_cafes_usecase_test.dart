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
    int radiusMeters = 10000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    return _cafes;
  }

  @override
  Future<NearbyCafesResult> getNearbyCafesWithStatus({
    required double userLat,
    required double userLng,
    int radiusMeters = 10000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    return NearbyCafesResult(cafes: _cafes);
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

  test('sorts results by nearest, cheapest, and best WFC score', () async {
    const budgetCafe = Cafe(
      id: '3',
      name: 'Kopi Hemat',
      address: 'Jl. Merdeka',
      city: 'Purwokerto',
      minPrice: 12000,
      outletStatus: OutletStatus.terbatas,
      wifiSpeed: WifiSpeed.standar,
      noiseLevel: NoiseLevel.ramai,
      photos: [],
      lat: -7.415,
      lng: 109.235,
      distanceMeters: 900,
      facilities: [],
      openingHours: {'senin': '08:00-22:00'},
    );
    const proWfcCafe = Cafe(
      id: '4',
      name: 'Studio WFC Pro',
      address: 'Jl. Kampus',
      city: 'Purwokerto',
      minPrice: 25000,
      outletStatus: OutletStatus.banyak,
      wifiSpeed: WifiSpeed.kencang,
      noiseLevel: NoiseLevel.tenang,
      photos: [],
      lat: -7.405,
      lng: 109.248,
      distanceMeters: 1200,
      facilities: [FacilityType.acIndoor, FacilityType.musala],
      openingHours: {'senin': '08:00-22:00'},
    );

    const sortUseCase = GetNearbyCafesUseCase(
      _FakeCafeRepository([
        budgetCafe,
        proWfcCafe,
        alwaysOpenCafe,
        daytimeCafe,
      ]),
    );

    final nearest = await sortUseCase(
      userLat: -7.42,
      userLng: 109.23,
      filter: const CafeFilter(sortBy: CafeSortBy.nearest),
      now: DateTime(2026, 12, 21, 10, 0),
    );
    expect(nearest.map((c) => c.id).toList(), ['1', '2', '3', '4']);

    final cheapest = await sortUseCase(
      userLat: -7.42,
      userLng: 109.23,
      filter: const CafeFilter(sortBy: CafeSortBy.cheapest),
      now: DateTime(2026, 12, 21, 10, 0),
    );
    expect(cheapest.map((c) => c.id).toList(), ['3', '1', '2', '4']);

    final bestWfc = await sortUseCase(
      userLat: -7.42,
      userLng: 109.23,
      filter: const CafeFilter(sortBy: CafeSortBy.bestWfc),
      now: DateTime(2026, 12, 21, 10, 0),
    );
    expect(bestWfc.first.id, '4');
    expect(proWfcCafe.wfcScore, 13);
    expect(budgetCafe.wfcScore, 5);
  });

  test('CafeFilter tracks sortBy and radiusMeters in counts and equality', () {
    const base = CafeFilter();
    expect(base.sortBy, CafeSortBy.nearest);
    expect(base.radiusMeters, CafeFilter.defaultRadiusMeters);
    expect(base.activeAdvancedFilterCount, 0);
    expect(base.hasAnyFilter, isFalse);

    final customized = base.copyWith(
      sortBy: CafeSortBy.cheapest,
      radiusMeters: 2000,
    );
    expect(customized.activeAdvancedFilterCount, 2);
    expect(customized.hasAnyFilter, isTrue);
    expect(customized == base, isFalse);
    expect(customized.reset(), base);
  });
}
