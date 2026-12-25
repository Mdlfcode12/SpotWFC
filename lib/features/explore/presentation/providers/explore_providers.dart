import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';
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

/// Optional Supabase client provided when `--dart-define` credentials exist.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

/// Controls whether OpenStreetMap tile images are requested over the network.
/// Overridden to `false` in widget tests for deterministic rendering.
final enableMapTilesProvider = Provider<bool>((ref) => true);

final externalMapLauncherProvider = Provider<ExternalMapLauncher>(
  (ref) => const UrlExternalMapLauncher(),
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

final nearbyCafesProvider = FutureProvider<List<Cafe>>((ref) {
  final location = ref.watch(userLocationProvider);
  final filter = ref.watch(cafeFilterProvider);
  final useCase = ref.watch(getNearbyCafesUseCaseProvider);

  return useCase(
    userLat: location.lat,
    userLng: location.lng,
    radiusMeters: AppConfig.defaultSearchRadiusMeters,
    filter: filter,
    city: location.isGps ? null : location.city,
  );
});

final bookmarkedCafesProvider = FutureProvider<List<Cafe>>((ref) {
  final ids = ref.watch(bookmarkedIdsProvider);
  if (ids.isEmpty) {
    return const [];
  }
  final location = ref.watch(userLocationProvider);
  final repository = ref.watch(cafeRepositoryProvider);
  return repository.getCafesByIds(
    ids.toList(),
    userLat: location.lat,
    userLng: location.lng,
  );
});
