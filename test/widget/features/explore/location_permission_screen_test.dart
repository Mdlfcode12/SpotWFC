import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/domain/repositories/location_service.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

class _StubLocationService implements LocationService {
  _StubLocationService(this.result);

  final LocationFetchResult result;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<LocationFetchResult> requestCurrentLocation() async => result;
}

void main() {
  testWidgets('cold start enters app when GPS permission is granted', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = _StubLocationService(
      const LocationFetchResult(
        status: LocationAccessStatus.granted,
        location: UserLocation(
          lat: -7.4243,
          lng: 109.2302,
          label: 'GPS Aktif',
          city: null,
          isGps: true,
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationServiceProvider.overrideWithValue(service),
        ],
        child: const SpotWfcApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Temukan Spot WFC Terdekat'), findsOneWidget);
    await tester.tap(find.text('Izinkan Lokasi'));
    await tester.pumpAndSettle();

    expect(find.text('SpotWFC'), findsOneWidget);
    expect(find.text('GPS Aktif'), findsOneWidget);
  });

  testWidgets('shows feedback on denial and allows manual city selection', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = _StubLocationService(
      const LocationFetchResult(
        status: LocationAccessStatus.denied,
        message: 'Izin lokasi ditolak.',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationServiceProvider.overrideWithValue(service),
        ],
        child: const SpotWfcApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Izinkan Lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Izin lokasi ditolak.'), findsOneWidget);

    await tester.tap(find.text('Pilih Kota Manual'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Area Pencarian'), findsOneWidget);

    await tester.tap(find.text('Purwokerto'));
    await tester.pumpAndSettle();

    expect(find.text('SpotWFC'), findsOneWidget);
    expect(find.text('Purwokerto'), findsOneWidget);
  });
}
