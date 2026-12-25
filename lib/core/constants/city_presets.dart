/// Immutable preset coordinate for manual city selection fallback (PRD 4.2).
/// Pure Dart — must not import Flutter.
class CityPreset {
  const CityPreset({
    required this.name,
    required this.province,
    required this.lat,
    required this.lng,
  });

  final String name;
  final String province;
  final double lat;
  final double lng;
}

abstract final class CityPresets {
  static const CityPreset purwokerto = CityPreset(
    name: 'Purwokerto',
    province: 'Jawa Tengah',
    lat: -7.4243,
    lng: 109.2302,
  );

  static const List<CityPreset> all = [
    purwokerto,
    CityPreset(
      name: 'Yogyakarta',
      province: 'DI Yogyakarta',
      lat: -7.7956,
      lng: 110.3695,
    ),
    CityPreset(
      name: 'Semarang',
      province: 'Jawa Tengah',
      lat: -6.9667,
      lng: 110.4167,
    ),
    CityPreset(
      name: 'Bandung',
      province: 'Jawa Barat',
      lat: -6.9175,
      lng: 107.6191,
    ),
    CityPreset(
      name: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      lat: -6.2615,
      lng: 106.8106,
    ),
  ];

  static CityPreset get defaultCity => purwokerto;
}
