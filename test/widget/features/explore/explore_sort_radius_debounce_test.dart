import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/explore_screen.dart';

void main() {
  testWidgets(
    'debounces search input for 300ms and cleans up timer on dispose',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        locationOnboardingCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableMapTilesProvider.overrideWithValue(false),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ExploreScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'TidakAdaKafeXYZ');
      await tester.pump(const Duration(milliseconds: 100));
      // Still waiting for debounce window; empty state must not appear yet.
      expect(find.text('Belum ada spot yang cocok'), findsNothing);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada spot yang cocok'), findsOneWidget);
    },
  );

  testWidgets(
    'applies sort by cheapest and 2 km radius from FilterBottomSheet',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        locationOnboardingCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      late ProviderContainer container;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableMapTilesProvider.overrideWithValue(false),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                home: const ExploreScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Urutkan Berdasarkan'), findsOneWidget);
      expect(find.text('Radius Pencarian'), findsOneWidget);

      await tester.tap(find.text('Termurah'));
      await tester.tap(find.text('2 km'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Terapkan Filter (2)'));
      await tester.pumpAndSettle();

      final filter = container.read(cafeFilterProvider);
      expect(filter.sortBy, CafeSortBy.cheapest);
      expect(filter.radiusMeters, 2000);
      expect(filter.activeAdvancedFilterCount, 2);
    },
  );

  testWidgets('shows OfflineFallbackBanner when state indicates fallback', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      locationOnboardingCompletedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    const sample = Cafe(
      id: 'offline-1',
      name: 'Kopi Cadangan',
      address: 'Jl. Offline No. 1',
      city: 'Purwokerto',
      minPrice: 15000,
      outletStatus: OutletStatus.banyak,
      wifiSpeed: WifiSpeed.kencang,
      noiseLevel: NoiseLevel.tenang,
      photos: [],
      lat: -7.42,
      lng: 109.23,
      distanceMeters: 250,
      facilities: [],
      openingHours: {'senin': '08:00-22:00'},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          enableMapTilesProvider.overrideWithValue(false),
          nearbyCafesStateProvider.overrideWith(
            (ref) async => const NearbyCafesState(
              cafes: [sample],
              isOfflineFallback: true,
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ExploreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menampilkan data offline lokal.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.text('Kopi Cadangan'), findsOneWidget);
  });
}
