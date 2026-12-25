import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/domain/repositories/location_service.dart';

/// [LocationService] implementation powered by `geolocator` using high-accuracy
/// GPS / Fused Location Provider with indoor fallback.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const Duration _bestTimeout = Duration(seconds: 15);
  static const Duration _highTimeout = Duration(seconds: 8);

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

      final isApproximate = await _isApproximateLocation();
      final position = await _acquirePosition();
      if (position == null) {
        return const LocationFetchResult(
          status: LocationAccessStatus.error,
          message:
              'Waktu deteksi lokasi habis. Pastikan sinyal GPS aktif atau '
              'pilih kota manual.',
        );
      }

      final accuracy = position.accuracy > 0 ? position.accuracy : null;
      return LocationFetchResult(
        status: LocationAccessStatus.granted,
        location: UserLocation(
          lat: position.latitude,
          lng: position.longitude,
          label: 'GPS Aktif',
          city: null,
          isGps: true,
          accuracyMeters: accuracy,
          isApproximate: isApproximate,
        ),
        message: isApproximate
            ? 'Aplikasi menggunakan Lokasi Perkiraan. Aktifkan Lokasi Tepat '
                  '(Precise Location) di Pengaturan agar titik lebih akurat.'
            : null,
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

  Future<Position?> _acquirePosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: _bestTimeout,
        ),
      );
    } on TimeoutException {
      // Fallback for indoor environments where high-precision fix is slow.
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _highTimeout,
        ),
      );
    } on TimeoutException {
      // Final fallback to cached last-known coordinate.
    }

    try {
      return await Geolocator.getLastKnownPosition();
    } on Exception {
      return null;
    }
  }

  Future<bool> _isApproximateLocation() async {
    try {
      final accuracyStatus = await Geolocator.getLocationAccuracy();
      return accuracyStatus == LocationAccuracyStatus.reduced;
    } on Exception {
      return false;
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
