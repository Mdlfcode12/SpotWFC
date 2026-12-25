import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/bookmarks/data/bookmark_repository_impl.dart';
import 'package:spot_wfc/features/explore/data/models/cafe_dto.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

void main() {
  const sampleCafe = Cafe(
    id: 'cafe-1',
    name: 'Kopi Ruang Fokus',
    address: 'Jl. HR Boenyamin No. 48',
    city: 'Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4059,
    lng: 109.2478,
    distanceMeters: 400,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {'senin': '08:00-22:00'},
  );

  test('toggles and persists bookmarked cafe IDs locally', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = BookmarkRepositoryImpl(prefs);

    expect(repo.loadBookmarkedIds(), isEmpty);

    final afterAdd = await repo.toggleBookmark('cafe-1');
    expect(afterAdd, {'cafe-1'});
    expect(prefs.getStringList(BookmarkRepositoryImpl.storageKey), ['cafe-1']);

    final afterSecondAdd = await repo.toggleBookmark('cafe-2');
    expect(afterSecondAdd, {'cafe-1', 'cafe-2'});

    final afterRemove = await repo.toggleBookmark('cafe-1');
    expect(afterRemove, {'cafe-2'});
    expect(repo.loadBookmarkedIds(), {'cafe-2'});
  });

  test('caches and removes offline Cafe snapshots cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = BookmarkRepositoryImpl(prefs);

    final roundTrip = CafeDto.fromJson(
      CafeDto.fromEntity(sampleCafe).toJson(),
    ).toEntity();
    expect(roundTrip, sampleCafe);

    await repo.toggleBookmark(sampleCafe.id);
    await repo.cacheBookmarkedCafe(sampleCafe);
    expect(repo.loadCachedBookmarkedCafes(), [sampleCafe]);

    await repo.removeCachedCafe(sampleCafe.id);
    expect(repo.loadCachedBookmarkedCafes(), isEmpty);
  });
}
