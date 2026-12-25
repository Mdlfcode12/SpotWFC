import 'package:spot_wfc/core/utils/distance_calculator.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';

/// Offline/fallback seed datasource containing 12 sample WFC spots in
/// Purwokerto, synchronized with `supabase/seed.sql`.
class LocalSeedCafeDataSource {
  const LocalSeedCafeDataSource();

  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 5000,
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

const List<Cafe> _seedCafes = [
  Cafe(
    id: '10000000-0000-4000-8000-000000000001',
    name: 'Kopi Ruang Fokus Unsoed',
    address: 'Jl. HR Boenyamin No. 48, Bancarkembar, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4059,109.2478',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4059,
    lng: 109.2478,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
    ],
    openingHours: {
      'senin': '08:00-23:00',
      'selasa': '08:00-23:00',
      'rabu': '08:00-23:00',
      'kamis': '08:00-23:00',
      'jumat': '08:00-23:00',
      'sabtu': '09:00-23:30',
      'minggu': '09:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000002',
    name: 'Seduh & Kerja GOR Satria',
    address: 'Jl. Prof. Dr. Suharso No. 12, Mangunjaya, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4192,109.2496',
    minPrice: 22000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4192,
    lng: 109.2496,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
    ],
    openingHours: {
      'senin': '07:30-23:00',
      'selasa': '07:30-23:00',
      'rabu': '07:30-23:00',
      'kamis': '07:30-23:00',
      'jumat': '07:30-23:30',
      'sabtu': '08:00-00:00',
      'minggu': '08:00-23:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000003',
    name: 'Titik Koma Karangwangkal',
    address: 'Jl. Kampus No. 19, Karangwangkal, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4021,109.2518',
    minPrice: 15000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4021,
    lng: 109.2518,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {
      'senin': '08:00-22:00',
      'selasa': '08:00-22:00',
      'rabu': '08:00-22:00',
      'kamis': '08:00-22:00',
      'jumat': '08:00-22:00',
      'sabtu': '09:00-22:00',
      'minggu': '09:00-21:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000004',
    name: 'Basecamp 24 Jam Sudirman',
    address: 'Jl. Jenderal Sudirman No. 214, Sokanegara, Purwokerto Timur',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4241,109.2368',
    minPrice: 20000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4241,
    lng: 109.2368,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
      FacilityType.smokingArea,
      FacilityType.open24h,
    ],
    openingHours: {
      'senin': '00:00-24:00',
      'selasa': '00:00-24:00',
      'rabu': '00:00-24:00',
      'kamis': '00:00-24:00',
      'jumat': '00:00-24:00',
      'sabtu': '00:00-24:00',
      'minggu': '00:00-24:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000005',
    name: 'Alun-Alun Roastery',
    address: 'Jl. Masjid No. 7, Purwokerto Barat',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4246,109.2289',
    minPrice: 25000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4246,
    lng: 109.2289,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.parkirMobil],
    openingHours: {
      'senin': '08:00-22:00',
      'selasa': '08:00-22:00',
      'rabu': '08:00-22:00',
      'kamis': '08:00-22:00',
      'jumat': '08:00-22:30',
      'sabtu': '08:00-23:00',
      'minggu': '08:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000006',
    name: 'Sudut Teduh Bancarkembar',
    address: 'Jl. Dr. Angka No. 31, Bancarkembar, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4125,109.2421',
    minPrice: 23000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4125,
    lng: 109.2421,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {
      'senin': '08:00-21:30',
      'selasa': '08:00-21:30',
      'rabu': '08:00-21:30',
      'kamis': '08:00-21:30',
      'jumat': '08:00-22:00',
      'sabtu': '09:00-22:00',
      'minggu': 'tutup',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000007',
    name: 'Kopi Lantai Dua Grendeng',
    address: 'Jl. Riyanto No. 55, Grendeng, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4008,109.2451',
    minPrice: 16000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.ramai,
    photos: [],
    lat: -7.4008,
    lng: 109.2451,
    distanceMeters: 0,
    facilities: [FacilityType.smokingArea],
    openingHours: {
      'senin': '10:00-02:00',
      'selasa': '10:00-02:00',
      'rabu': '10:00-02:00',
      'kamis': '10:00-02:00',
      'jumat': '10:00-02:00',
      'sabtu': '10:00-02:00',
      'minggu': '10:00-01:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000008',
    name: 'Ruang Ketik Pabuaran',
    address: 'Jl. Kalisari No. 8, Pabuaran, Purwokerto Utara',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.3989,109.2392',
    minPrice: 21000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.3989,
    lng: 109.2392,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {
      'senin': '08:00-22:00',
      'selasa': '08:00-22:00',
      'rabu': '08:00-22:00',
      'kamis': '08:00-22:00',
      'jumat': '08:00-22:00',
      'sabtu': '08:00-22:00',
      'minggu': '09:00-21:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000009',
    name: 'Espresso Corner Stasiun',
    address: 'Jl. Stasiun Purwokerto No. 3, Bantarsoka, Purwokerto Barat',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4193,109.2225',
    minPrice: 28000,
    outletStatus: OutletStatus.terbatas,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4193,
    lng: 109.2225,
    distanceMeters: 0,
    facilities: [FacilityType.acIndoor, FacilityType.parkirMobil],
    openingHours: {
      'senin': '06:30-21:00',
      'selasa': '06:30-21:00',
      'rabu': '06:30-21:00',
      'kamis': '06:30-21:00',
      'jumat': '06:30-21:30',
      'sabtu': '07:00-21:30',
      'minggu': '07:00-21:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000010',
    name: 'Balkon Kopi Berkoh',
    address: 'Jl. Gerilya Timur No. 102, Berkoh, Purwokerto Selatan',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4342,109.2564',
    minPrice: 30000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.standar,
    noiseLevel: NoiseLevel.sedang,
    photos: [],
    lat: -7.4342,
    lng: 109.2564,
    distanceMeters: 0,
    facilities: [FacilityType.parkirMobil, FacilityType.smokingArea],
    openingHours: {
      'senin': '09:00-22:30',
      'selasa': '09:00-22:30',
      'rabu': '09:00-22:30',
      'kamis': '09:00-22:30',
      'jumat': '09:00-23:00',
      'sabtu': '09:00-23:30',
      'minggu': '09:00-22:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000011',
    name: 'Kedai Senja Purwokerto Selatan',
    address: 'Jl. Wahid Hasyim No. 67, Karangklesem, Purwokerto Selatan',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4388,109.2355',
    minPrice: 17000,
    outletStatus: OutletStatus.tidakAda,
    wifiSpeed: WifiSpeed.lemot,
    noiseLevel: NoiseLevel.ramai,
    photos: [],
    lat: -7.4388,
    lng: 109.2355,
    distanceMeters: 0,
    facilities: [FacilityType.smokingArea],
    openingHours: {
      'senin': '15:00-23:00',
      'selasa': '15:00-23:00',
      'rabu': '15:00-23:00',
      'kamis': '15:00-23:00',
      'jumat': '15:00-23:30',
      'sabtu': '15:00-00:00',
      'minggu': '15:00-23:00',
    },
  ),
  Cafe(
    id: '10000000-0000-4000-8000-000000000012',
    name: 'Paviliun Kopi Overste',
    address: 'Jl. Overste Isdiman No. 14, Jatiwinangun, Purwokerto Lor',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4198,109.2408',
    minPrice: 35000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4198,
    lng: 109.2408,
    distanceMeters: 0,
    facilities: [
      FacilityType.acIndoor,
      FacilityType.musala,
      FacilityType.parkirMobil,
    ],
    openingHours: {
      'senin': '08:00-22:00',
      'selasa': '08:00-22:00',
      'rabu': '08:00-22:00',
      'kamis': '08:00-22:00',
      'jumat': '08:00-22:30',
      'sabtu': '08:00-23:00',
      'minggu': '09:00-21:30',
    },
  ),
];
