import 'package:spot_wfc/core/constants/city_presets.dart';

/// Result status when requesting the user's current GPS coordinates.
/// Pure Dart — must not import Flutter.
enum LocationAccessStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  error,
}

/// Immutable representation of the active user search origin (GPS or manual
/// city preset). Pure Dart — must not import Flutter.
class UserLocation {
  const UserLocation({
    required this.lat,
    required this.lng,
    required this.label,
    required this.city,
    required this.isGps,
  });

  factory UserLocation.fromCityPreset(CityPreset preset) {
    return UserLocation(
      lat: preset.lat,
      lng: preset.lng,
      label: preset.name,
      city: preset.name,
      isGps: false,
    );
  }

  final double lat;
  final double lng;
  final String label;
  final String? city;
  final bool isGps;

  UserLocation copyWith({
    double? lat,
    double? lng,
    String? label,
    String? city,
    bool? isGps,
  }) {
    return UserLocation(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      label: label ?? this.label,
      city: city ?? this.city,
      isGps: isGps ?? this.isGps,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is UserLocation &&
        other.lat == lat &&
        other.lng == lng &&
        other.label == label &&
        other.city == city &&
        other.isGps == isGps;
  }

  @override
  int get hashCode => Object.hash(lat, lng, label, city, isGps);
}

/// Immutable response object returned by [LocationService].
class LocationFetchResult {
  const LocationFetchResult({
    required this.status,
    this.location,
    this.message,
  });

  final LocationAccessStatus status;
  final UserLocation? location;
  final String? message;

  bool get isGranted =>
      status == LocationAccessStatus.granted && location != null;
}
