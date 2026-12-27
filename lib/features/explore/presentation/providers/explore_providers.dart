import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';
import 'package:spot_wfc/core/services/spot_share_service.dart';
import 'package:spot_wfc/core/utils/distance_calculator.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/datasources/local_seed_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/data/datasources/supabase_cafe_datasource.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_report_repository_impl.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_repository_impl.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_report_repository.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_repository.dart';
import 'package:spot_wfc/features/explore/domain/usecases/get_nearby_cafes_usecase.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Display mode toggle for the Explore screen (PRD Section 4.2).
enum ExploreViewMode { list, map }

/// Free tile styles supported without an API key.
enum MapTileStyle {
  voyager(
    'Peta Bersih',
    'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
  ),
  osmStandard('Detail OSM', 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');

  const MapTileStyle(this.label, this.urlTemplate);

  final String label;
  final String urlTemplate;
}

/// Optional Supabase client provided when `--dart-define` credentials exist.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

/// Controls whether map tile images are requested over the network.
/// Overridden to `false` in widget tests for deterministic rendering.
final enableMapTilesProvider = Provider<bool>((ref) => true);

/// Debounce duration applied to the Explore search input before triggering
/// repository/RPC fetches.
final searchDebounceDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 300),
);

/// Result wrapper combining nearby cafes with offline-fallback metadata.
class NearbyCafesState {
  const NearbyCafesState({required this.cafes, this.isOfflineFallback = false});

  final List<Cafe> cafes;
  final bool isOfflineFallback;
}

final mapTileStyleProvider = StateProvider<MapTileStyle>(
  (ref) => MapTileStyle.voyager,
);

final externalMapLauncherProvider = Provider<ExternalMapLauncher>(
  (ref) => const UrlExternalMapLauncher(),
);

final spotShareServiceProvider = Provider<SpotShareService>(
  (ref) => const UrlSpotShareService(),
);

final exploreViewModeProvider = StateProvider<ExploreViewMode>(
  (ref) => ExploreViewMode.list,
);

final selectedMapCafeIdProvider = StateProvider<String?>((ref) => null);

final cafeReportRepositoryProvider = Provider<CafeReportRepository>((ref) {
  return CafeReportRepositoryImpl(
    prefs: ref.watch(sharedPreferencesProvider),
    client: ref.watch(supabaseClientProvider),
  );
});

final cafeRepositoryProvider = Provider<CafeRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return CafeRepositoryImpl(
    localDataSource: const LocalSeedCafeDataSource(),
    remoteDataSource: client != null ? SupabaseCafeDataSource(client) : null,
  );
});

final getNearbyCafesUseCaseProvider = Provider<GetNearbyCafesUseCase>(
  (ref) => GetNearbyCafesUseCase(ref.watch(cafeRepositoryProvider)),
);

final cafeFilterProvider = NotifierProvider<CafeFilterNotifier, CafeFilter>(
  CafeFilterNotifier.new,
);

class CafeFilterNotifier extends Notifier<CafeFilter> {
  @override
  CafeFilter build() => const CafeFilter();

  void toggleOpenNow() {
    state = state.copyWith(openNowOnly: !state.openNowOnly);
  }

  void toggleHighOutlets() {
    final next = state.outletStatus == OutletStatus.banyak
        ? null
        : OutletStatus.banyak;
    state = state.copyWith(outletStatus: next);
  }

  void toggleFastWifi() {
    final next = state.wifiSpeed == WifiSpeed.kencang
        ? null
        : WifiSpeed.kencang;
    state = state.copyWith(wifiSpeed: next);
  }

  void toggleQuietNoise() {
    final next = state.noiseLevel == NoiseLevel.tenang
        ? null
        : NoiseLevel.tenang;
    state = state.copyWith(noiseLevel: next);
  }

  void toggleUnder25k() {
    final next = state.maxPrice == CafeFilter.quickUnder25kPrice
        ? null
        : CafeFilter.quickUnder25kPrice;
    state = state.copyWith(maxPrice: next);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void applyFilter(CafeFilter filter) {
    state = filter;
  }

  void reset() {
    state = const CafeFilter();
  }
}

final nearbyCafesStateProvider = FutureProvider<NearbyCafesState>((ref) async {
  final location = ref.watch(userLocationProvider);
  final filter = ref.watch(cafeFilterProvider);
  final useCase = ref.watch(getNearbyCafesUseCaseProvider);

  final result = await useCase.callWithStatus(
    userLat: location.lat,
    userLng: location.lng,
    radiusMeters: filter.radiusMeters,
    filter: filter,
    city: location.isGps ? null : location.city,
  );
  return NearbyCafesState(
    cafes: result.cafes,
    isOfflineFallback: result.isOfflineFallback,
  );
});

final nearbyCafesProvider = FutureProvider<List<Cafe>>((ref) async {
  final state = await ref.watch(nearbyCafesStateProvider.future);
  return state.cafes;
});

final bookmarkedCafesProvider = FutureProvider<List<Cafe>>((ref) async {
  final ids = ref.watch(bookmarkedIdsProvider);
  if (ids.isEmpty) {
    return const [];
  }
  final location = ref.watch(userLocationProvider);
  final cafeRepository = ref.watch(cafeRepositoryProvider);
  final bookmarkRepository = ref.watch(bookmarkRepositoryProvider);

  final cachedMap = <String, Cafe>{
    for (final cafe in bookmarkRepository.loadCachedBookmarkedCafes())
      cafe.id: cafe,
  };

  List<Cafe> fetched = const [];
  try {
    fetched = await cafeRepository.getCafesByIds(
      ids.toList(),
      userLat: location.lat,
      userLng: location.lng,
    );
  } on Exception {
    // Keep cached snapshots available offline when fetch fails.
  }

  final mergedMap = <String, Cafe>{...cachedMap};
  for (final cafe in fetched) {
    mergedMap[cafe.id] = cafe;
  }

  final result = <Cafe>[];
  for (final id in ids) {
    final cafe = mergedMap[id];
    if (cafe == null) {
      continue;
    }
    final distance = DistanceCalculator.calculateDistanceMeters(
      startLat: location.lat,
      startLng: location.lng,
      endLat: cafe.lat,
      endLng: cafe.lng,
    );
    result.add(cafe.copyWith(distanceMeters: distance));
  }

  result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  if (fetched.isNotEmpty) {
    await bookmarkRepository.syncCachedCafes(result);
  }
  return List<Cafe>.unmodifiable(result);
});
