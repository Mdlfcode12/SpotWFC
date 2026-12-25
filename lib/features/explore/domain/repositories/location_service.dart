import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';

/// Pure Dart contract for requesting GPS location permissions and coordinates.
abstract interface class LocationService {
  Future<LocationFetchResult> requestCurrentLocation();

  Future<bool> openLocationSettings();
}
