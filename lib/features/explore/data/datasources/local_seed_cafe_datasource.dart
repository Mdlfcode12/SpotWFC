import 'package:spot_wfc/core/utils/distance_calculator.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

/// Offline/fallback seed datasource containing 12 real WFC cafes in Purwokerto,
/// synchronized with `supabase/seed.sql`.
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
    for (final seed in _seedCafes) {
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
    final matches = _seedCafes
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

const Map<String, String> _everyday08to23 = {
  'senin': '08:00-23:00',
  'selasa': '08:00-23:00',
  'rabu': '08:00-23:00',
  'kamis': '08:00-23:00',
  'jumat': '08:00-23:00',
  'sabtu': '08:00-23:00',
  'minggu': '08:00-23:00',
};

const Map<String, String> _everyday24h = {
  'senin': '00:00-24:00',
  'selasa': '00:00-24:00',
  'rabu': '00:00-24:00',
  'kamis': '00:00-24:00',
  'jumat': '00:00-24:00',
  'sabtu': '00:00-24:00',
  'minggu': '00:00-24:00',
};

const List<Cafe> _seedCafes = [
  Cafe(
    id: '10000000-0000-4000-8000-000000000001',
    name: 'Praketa Kopi',
    address: 'Jl. H.R. Boenyamin No. 129, Bancarkembar, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Praketa+Kopi+Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4083,
    lng: 109.2469,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
    ],
    openingHours: _everyday08to23,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000002',
    name: 'Hetero Space Banyumas',
    address:
        'Jl. Jend. Gatot Subroto No. 67 (Eks Bakorwil III), Purwanegara, '
        'Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Hetero+Space+Banyumas+Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4216344,
    lng: 109.2378608,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
    ],
    openingHours: {
      'senin': '09:00-22:00',
      'selasa': '09:00-22:00',
      'rabu': '09:00-22:00',
      'kamis': '09:00-22:00',
      'jumat': '09:00-22:00',
      'sabtu': '09:00-22:00',
      'minggu': '09:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000003',
    name: 'Society Coffee House',
    address: 'Jl. Prof. Dr. Suharso No. 9B, Arcawinangun, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Society+Coffee+House+Purwokerto',
    minPrice: 25000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4177013,
    lng: 109.2521809,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
    ],
    openingHours: {
      'senin': '09:00-00:00',
      'selasa': '09:00-00:00',
      'rabu': '09:00-00:00',
      'kamis': '09:00-00:00',
      'jumat': '09:00-00:00',
      'sabtu': '09:00-00:00',
      'minggu': '11:00-00:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000004',
    name: "Cold 'N Brew Purwokerto (PCC)",
    address: 'Jl. Jend. Sudirman No. 296, Purwanegara, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Cold+N+Brew+Purwokerto',
    minPrice: 22000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4270781,
    lng: 109.2365167,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
      FacilityType.open24h,
    ],
    openingHours: _everyday24h,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000005',
    name: 'Loja De Cafe',
    address: 'Jl. H.R. Boenyamin No. 89, Bancarkembar, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Loja+De+Cafe+Purwokerto',
    minPrice: 20000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4092481,
    lng: 109.2454609,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
      FacilityType.open24h,
    ],
    openingHours: _everyday24h,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000006',
    name: 'Singgah Coffee and Book',
    address: 'Jl. Riyanto No. 29, Sumampir, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Singgah+Coffee+and+Book+Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.3998412,
    lng: 109.2411451,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: _everyday08to23,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000007',
    name: 'Quattro Cafe',
    address: 'Jl. Pungkuran No. 10, Sokanegara, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Quattro+Cafe+Purwokerto',
    minPrice: 28000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4221081,
    lng: 109.2307161,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.parkirMobil],
    openingHours: {
      'senin': '10:00-22:00',
      'selasa': '10:00-22:00',
      'rabu': '10:00-22:00',
      'kamis': '10:00-22:00',
      'jumat': '10:00-22:00',
      'sabtu': '10:00-22:00',
      'minggu': '10:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000008',
    name: 'Els Koffie',
    address: 'Jl. Prof. Dr. Suharso No. 2, Arcawinangun, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Els+Koffie+Purwokerto',
    minPrice: 22000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4172,
    lng: 109.2558,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.parkirMobil],
    openingHours: _everyday08to23,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000009',
    name: 'Radio Dalam Kopi',
    address: 'Jl. H.R. Boenyamin No. 103, Bancarkembar, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Radio+Dalam+Kopi+Purwokerto',
    minPrice: 16000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4087,
    lng: 109.2462,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: _everyday08to23,
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000010',
    name: 'Fore Coffee HR Boenyamin',
    address: 'Jl. Prof. Dr. H.R. Boenyamin, Glempang, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Fore+Coffee+HR+Boenyamin+Purwokerto',
    minPrice: 24000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4121,
    lng: 109.2390,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.parkirMobil],
    openingHours: {
      'senin': '07:00-22:00',
      'selasa': '07:00-22:00',
      'rabu': '07:00-22:00',
      'kamis': '07:00-22:00',
      'jumat': '07:00-22:00',
      'sabtu': '07:00-22:00',
      'minggu': '07:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000011',
    name: 'Hangout Coffee Eat & Talk',
    address: 'Jl. Prof. Dr. H.R. Boenyamin, Glempang, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Hangout+Coffee+Eat+and+Talk+Purwokerto',
    minPrice: 25000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.ramai,
    photos: [],
    lat: -7.4134,
    lng: 109.2402,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
    ],
    openingHours: {
      'senin': '10:00-23:00',
      'selasa': '10:00-23:00',
      'rabu': '10:00-23:00',
      'kamis': '10:00-23:00',
      'jumat': '10:00-23:00',
      'sabtu': '10:00-23:00',
      'minggu': '10:00-23:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000012',
    name: 'Level Up Resto & Bar',
    address: 'Jl. Stadion I, Karangbawang, Purwokerto Kulon',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Level+Up+Resto+and+Bar+Purwokerto',
    minPrice: 25000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.ramai,
    photos: [],
    lat: -7.4324401,
    lng: 109.2428779,
    distanceMeters: 0,
    facilities: [FacilityType.parkirMobil, FacilityType.smokingArea],
    openingHours: {
      'senin': '14:00-02:00',
      'selasa': '14:00-02:00',
      'rabu': '14:00-02:00',
      'kamis': '14:00-02:00',
      'jumat': '14:00-02:00',
      'sabtu': '14:00-02:00',
      'minggu': '14:00-02:00',
    },
  ),
];
