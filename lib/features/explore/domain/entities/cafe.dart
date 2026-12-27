/// Power outlet availability status for a WFC cafe spot.
/// Pure Dart — must not import Flutter.
enum OutletStatus {
  banyak('banyak', 'Colokan Banyak', 'Banyak (Tiap Meja)'),
  terbatas('terbatas', 'Colokan Terbatas', 'Terbatas'),
  tidakAda('tidak_ada', 'Tanpa Colokan', 'Tidak Ada');

  const OutletStatus(this.value, this.shortLabel, this.label);

  final String value;
  final String shortLabel;
  final String label;

  static OutletStatus fromValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'banyak' => OutletStatus.banyak,
      'terbatas' => OutletStatus.terbatas,
      'tidak_ada' => OutletStatus.tidakAda,
      _ => OutletStatus.terbatas,
    };
  }
}

/// Wi-Fi speed and stability classification for remote work.
enum WifiSpeed {
  kencang('kencang', 'Wi-Fi Kencang', 'Kencang (Meeting Aman)'),
  standar('standar', 'Wi-Fi Standar', 'Standar (Browsing Lancar)'),
  lemot('lemot', 'Wi-Fi Lemot', 'Lemot');

  const WifiSpeed(this.value, this.shortLabel, this.label);

  final String value;
  final String shortLabel;
  final String label;

  static WifiSpeed fromValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'kencang' => WifiSpeed.kencang,
      'standar' => WifiSpeed.standar,
      'lemot' => WifiSpeed.lemot,
      _ => WifiSpeed.standar,
    };
  }
}

/// Acoustic / ambience level of the cafe space.
enum NoiseLevel {
  tenang('tenang', 'Tenang', 'Tenang (Deep Work)'),
  sedang('sedang', 'Sedang', 'Sedang'),
  ramai('ramai', 'Ramai', 'Ramai (Nongkrong)');

  const NoiseLevel(this.value, this.shortLabel, this.label);

  final String value;
  final String shortLabel;
  final String label;

  static NoiseLevel fromValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'tenang' => NoiseLevel.tenang,
      'sedang' => NoiseLevel.sedang,
      'ramai' => NoiseLevel.ramai,
      _ => NoiseLevel.sedang,
    };
  }
}

/// Supporting cafe facilities matching `public.facilities`.
enum FacilityType {
  acIndoor('ac_indoor', 'AC Indoor'),
  musala('musala', 'Musala'),
  parkirMobil('parkir_mobil', 'Parkir Mobil'),
  smokingArea('smoking_area', 'Area Merokok'),
  open24h('open_24h', 'Buka 24 Jam');

  const FacilityType(this.slug, this.label);

  final String slug;
  final String label;

  static FacilityType? fromSlug(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    for (final facility in FacilityType.values) {
      if (facility.slug == normalized) {
        return facility;
      }
    }
    return null;
  }
}

/// Immutable domain entity representing a Work From Cafe spot.
/// Pure Dart — must not import Flutter.
class Cafe {
  const Cafe({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.minPrice,
    required this.outletStatus,
    required this.wifiSpeed,
    required this.noiseLevel,
    required this.photos,
    required this.lat,
    required this.lng,
    required this.distanceMeters,
    required this.facilities,
    required this.openingHours,
    this.googleMapsUrl,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final int minPrice;
  final OutletStatus outletStatus;
  final WifiSpeed wifiSpeed;
  final NoiseLevel noiseLevel;
  final List<String> photos;
  final double lat;
  final double lng;
  final double distanceMeters;
  final List<FacilityType> facilities;
  final Map<String, String> openingHours;
  final String? googleMapsUrl;

  bool get isOpen24Hours => facilities.contains(FacilityType.open24h);

  /// Objective WFC suitability score derived from outlet availability, Wi-Fi
  /// speed, acoustic level, and essential work facilities (AC & musala).
  int get wfcScore {
    final outletPoints = switch (outletStatus) {
      OutletStatus.banyak => 4,
      OutletStatus.terbatas => 2,
      OutletStatus.tidakAda => 0,
    };
    final wifiPoints = switch (wifiSpeed) {
      WifiSpeed.kencang => 4,
      WifiSpeed.standar => 2,
      WifiSpeed.lemot => 0,
    };
    final noisePoints = switch (noiseLevel) {
      NoiseLevel.tenang => 3,
      NoiseLevel.sedang => 2,
      NoiseLevel.ramai => 1,
    };
    var bonus = 0;
    if (facilities.contains(FacilityType.acIndoor)) {
      bonus++;
    }
    if (facilities.contains(FacilityType.musala)) {
      bonus++;
    }
    return outletPoints + wifiPoints + noisePoints + bonus;
  }

  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.toStringAsFixed(0)} m';
    }
    return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }

  Cafe copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    int? minPrice,
    OutletStatus? outletStatus,
    WifiSpeed? wifiSpeed,
    NoiseLevel? noiseLevel,
    List<String>? photos,
    double? lat,
    double? lng,
    double? distanceMeters,
    List<FacilityType>? facilities,
    Map<String, String>? openingHours,
    String? googleMapsUrl,
  }) {
    return Cafe(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      minPrice: minPrice ?? this.minPrice,
      outletStatus: outletStatus ?? this.outletStatus,
      wifiSpeed: wifiSpeed ?? this.wifiSpeed,
      noiseLevel: noiseLevel ?? this.noiseLevel,
      photos: photos ?? this.photos,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      facilities: facilities ?? this.facilities,
      openingHours: openingHours ?? this.openingHours,
      googleMapsUrl: googleMapsUrl ?? this.googleMapsUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Cafe &&
        other.id == id &&
        other.name == name &&
        other.address == address &&
        other.city == city &&
        other.minPrice == minPrice &&
        other.outletStatus == outletStatus &&
        other.wifiSpeed == wifiSpeed &&
        other.noiseLevel == noiseLevel &&
        other.lat == lat &&
        other.lng == lng &&
        other.distanceMeters == distanceMeters &&
        other.googleMapsUrl == googleMapsUrl &&
        _listEquals(other.photos, photos) &&
        _listEquals(other.facilities, facilities) &&
        _mapEquals(other.openingHours, openingHours);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    address,
    city,
    minPrice,
    outletStatus,
    wifiSpeed,
    noiseLevel,
    lat,
    lng,
    distanceMeters,
    googleMapsUrl,
    Object.hashAll(photos),
    Object.hashAll(facilities),
    Object.hashAllUnordered(
      openingHours.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
