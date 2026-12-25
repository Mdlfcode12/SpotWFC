import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/domain/repositories/location_service.dart';

/// [LocationService] implementation powered by `geolocator`.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const Duration _locationTimeout = Duration(seconds: 10);

  @override
  Future<LocationFetchResult> requestCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFetchResult(
          status: LocationAccessStatus.serviceDisabled,
          message:
              'Layanan GPS perangkat nonaktif. Aktifkan lokasi atau pilih '
              'kota secara manual.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationFetchResult(
          status: LocationAccessStatus.denied,
          message:
              'Izin lokasi ditolak. Kamu tetap bisa menjelajah lewat pilihan '
              'kota manual.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationFetchResult(
          status: LocationAccessStatus.deniedForever,
          message:
              'Izin lokasi ditolak permanen. Buka Pengaturan untuk '
              'mengaktifkan atau pilih kota secara manual.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: _locationTimeout,
        ),
      );

      return LocationFetchResult(
        status: LocationAccessStatus.granted,
        location: UserLocation(
          lat: position.latitude,
          lng: position.longitude,
          label: 'GPS Aktif',
          city: null,
          isGps: true,
        ),
      );
    } on TimeoutException {
      return const LocationFetchResult(
        status: LocationAccessStatus.error,
        message:
            'Waktu deteksi lokasi habis. Pastikan sinyal GPS aktif atau pilih '
            'kota manual.',
      );
    } on Exception {
      return const LocationFetchResult(
        status: LocationAccessStatus.error,
        message:
            'Gagal membaca lokasi GPS saat ini. Silakan coba lagi atau pilih '
            'kota manual.',
      );
    }
  }

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } on Exception {
      return false;
    }
  }
}
