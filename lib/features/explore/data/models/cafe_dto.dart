import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Data transfer object mapping Supabase `get_nearby_cafes` RPC rows to [Cafe].
class CafeDto {
  const CafeDto({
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

  factory CafeDto.fromJson(Map<String, dynamic> json) {
    final rawOpeningHours = json['opening_hours'];
    final parsedOpeningHours = <String, String>{};
    if (rawOpeningHours is Map) {
      for (final entry in rawOpeningHours.entries) {
        final key = entry.key?.toString().trim().toLowerCase();
        final value = entry.value?.toString().trim();
        if (key != null && key.isNotEmpty && value != null) {
          parsedOpeningHours[key] = value;
        }
      }
    }

    final rawPhotos = json['photos'];
    final parsedPhotos = rawPhotos is List
        ? rawPhotos
              .map((item) => item?.toString().trim() ?? '')
              .where((url) => url.isNotEmpty)
              .toList()
        : <String>[];

    final rawFacilities = json['facilities'];
    final parsedFacilities = rawFacilities is List
        ? rawFacilities.map((item) => item?.toString().trim() ?? '').toList()
        : <String>[];

    return CafeDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Kafe Tanpa Nama',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? 'Purwokerto',
      minPrice: _parseInt(json['min_price']),
      outletStatus: json['outlet_status']?.toString() ?? 'terbatas',
      wifiSpeed: json['wifi_speed']?.toString() ?? 'standar',
      noiseLevel: json['noise_level']?.toString() ?? 'sedang',
      photos: List<String>.unmodifiable(parsedPhotos),
      lat: _parseDouble(json['lat']),
      lng: _parseDouble(json['lng']),
      distanceMeters: _parseDouble(json['distance_meters']),
      facilities: List<String>.unmodifiable(parsedFacilities),
      openingHours: Map<String, String>.unmodifiable(parsedOpeningHours),
      googleMapsUrl: _parseNullableString(json['google_maps_url']),
    );
  }

  final String id;
  final String name;
  final String address;
  final String city;
  final int minPrice;
  final String outletStatus;
  final String wifiSpeed;
  final String noiseLevel;
  final List<String> photos;
  final double lat;
  final double lng;
  final double distanceMeters;
  final List<String> facilities;
  final Map<String, String> openingHours;
  final String? googleMapsUrl;

  factory CafeDto.fromEntity(Cafe cafe) {
    return CafeDto(
      id: cafe.id,
      name: cafe.name,
      address: cafe.address,
      city: cafe.city,
      minPrice: cafe.minPrice,
      outletStatus: cafe.outletStatus.value,
      wifiSpeed: cafe.wifiSpeed.value,
      noiseLevel: cafe.noiseLevel.value,
      photos: List<String>.unmodifiable(cafe.photos),
      lat: cafe.lat,
      lng: cafe.lng,
      distanceMeters: cafe.distanceMeters,
      facilities: List<String>.unmodifiable(
        cafe.facilities.map((facility) => facility.slug).toList(),
      ),
      openingHours: Map<String, String>.unmodifiable(cafe.openingHours),
      googleMapsUrl: cafe.googleMapsUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'min_price': minPrice,
      'outlet_status': outletStatus,
      'wifi_speed': wifiSpeed,
      'noise_level': noiseLevel,
      'photos': photos,
      'lat': lat,
      'lng': lng,
      'distance_meters': distanceMeters,
      'facilities': facilities,
      'opening_hours': openingHours,
      'google_maps_url': googleMapsUrl,
    };
  }

  Cafe toEntity() {
    final mappedFacilities = facilities
        .map(FacilityType.fromSlug)
        .whereType<FacilityType>()
        .toList();

    return Cafe(
      id: id,
      name: name,
      address: address,
      city: city,
      minPrice: minPrice,
      outletStatus: OutletStatus.fromValue(outletStatus),
      wifiSpeed: WifiSpeed.fromValue(wifiSpeed),
      noiseLevel: NoiseLevel.fromValue(noiseLevel),
      photos: List<String>.unmodifiable(photos),
      lat: lat,
      lng: lng,
      distanceMeters: distanceMeters,
      facilities: List<FacilityType>.unmodifiable(mappedFacilities),
      openingHours: Map<String, String>.unmodifiable(openingHours),
      googleMapsUrl: googleMapsUrl,
    );
  }

  static int _parseInt(Object? raw) {
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.toInt();
    }
    if (raw is String) {
      return int.tryParse(raw.trim()) ?? 0;
    }
    return 0;
  }

  static double _parseDouble(Object? raw) {
    if (raw is double) {
      return raw;
    }
    if (raw is num) {
      return raw.toDouble();
    }
    if (raw is String) {
      return double.tryParse(raw.trim()) ?? 0;
    }
    return 0;
  }

  static String? _parseNullableString(Object? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
