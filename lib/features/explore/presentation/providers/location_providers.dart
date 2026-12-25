import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/services/geolocator_location_service.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/domain/repositories/location_service.dart';

const String locationOnboardingCompletedKey = 'location_onboarding_completed';
const String selectedCityNameKey = 'selected_city_name';

final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);

final locationOnboardingProvider =
    NotifierProvider<LocationOnboardingNotifier, bool>(
      LocationOnboardingNotifier.new,
    );

class LocationOnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(locationOnboardingCompletedKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(locationOnboardingCompletedKey, true);
    state = true;
  }
}

final userLocationProvider =
    NotifierProvider<UserLocationNotifier, UserLocation>(
      UserLocationNotifier.new,
    );

class UserLocationNotifier extends Notifier<UserLocation> {
  @override
  UserLocation build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCityName = prefs.getString(selectedCityNameKey);
    final preset = _findCityPreset(savedCityName) ?? CityPresets.defaultCity;
    return UserLocation.fromCityPreset(preset);
  }

  Future<void> selectCity(CityPreset preset) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(selectedCityNameKey, preset.name);
    state = UserLocation.fromCityPreset(preset);
  }

  Future<LocationFetchResult> requestGpsLocation() async {
    final service = ref.read(locationServiceProvider);
    final result = await service.requestCurrentLocation();
    final location = result.location;
    if (result.isGranted && location != null) {
      state = location;
    }
    return result;
  }

  static CityPreset? _findCityPreset(String? name) {
    if (name == null || name.trim().isEmpty) {
      return null;
    }
    final normalized = name.trim().toLowerCase();
    for (final preset in CityPresets.all) {
      if (preset.name.toLowerCase() == normalized) {
        return preset;
      }
    }
    return null;
  }
}
