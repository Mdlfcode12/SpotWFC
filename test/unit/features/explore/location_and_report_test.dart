import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_report_repository_impl.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/domain/repositories/location_service.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService(this.result);

  LocationFetchResult result;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<LocationFetchResult> requestCurrentLocation() async => result;
}

void main() {
  group('Location providers', () {
    test('persists onboarding completion and manual city selection', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(locationOnboardingProvider), isFalse);
      expect(container.read(userLocationProvider).city, 'Purwokerto');

      await container
          .read(locationOnboardingProvider.notifier)
          .completeOnboarding();
      expect(container.read(locationOnboardingProvider), isTrue);
      expect(prefs.getBool(locationOnboardingCompletedKey), isTrue);

      final bandung = CityPresets.all.firstWhere((c) => c.name == 'Bandung');
      await container.read(userLocationProvider.notifier).selectCity(bandung);
      expect(container.read(userLocationProvider).city, 'Bandung');
      expect(prefs.getString(selectedCityNameKey), 'Bandung');
    });

    test('updates userLocation when GPS permission is granted', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const gpsLocation = UserLocation(
        lat: -7.4059,
        lng: 109.2478,
        label: 'GPS Aktif',
        city: null,
        isGps: true,
      );
      final fakeService = _FakeLocationService(
        const LocationFetchResult(
          status: LocationAccessStatus.granted,
          location: gpsLocation,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(userLocationProvider.notifier)
          .requestGpsLocation();
      expect(result.isGranted, isTrue);
      expect(container.read(userLocationProvider), gpsLocation);
      expect(prefs.getString(locationModeKey), 'gps');
      expect(prefs.getDouble(lastGpsLatKey), -7.4059);
      expect(prefs.getDouble(lastGpsLngKey), 109.2478);

      // Simulate app restart with a fresh ProviderContainer.
      final restarted = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(restarted.dispose);
      final restored = restarted.read(userLocationProvider);
      expect(restored.isGps, isTrue);
      expect(restored.lat, -7.4059);
      expect(restored.lng, 109.2478);
    });

    test('formats displayLabel for city, precise GPS, and approximate GPS', () {
      final cityLoc = UserLocation.fromCityPreset(CityPresets.purwokerto);
      expect(cityLoc.displayLabel, 'Purwokerto');

      const preciseGps = UserLocation(
        lat: -7.41,
        lng: 109.24,
        label: 'GPS Aktif',
        city: null,
        isGps: true,
        accuracyMeters: 12.4,
      );
      expect(preciseGps.displayLabel, 'GPS (±12 m)');

      const approxGps = UserLocation(
        lat: -7.41,
        lng: 109.24,
        label: 'GPS Aktif',
        city: null,
        isGps: true,
        isApproximate: true,
      );
      expect(approxGps.displayLabel, 'GPS (Perkiraan)');
    });

    test('keeps previous city when GPS permission is denied', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeService = _FakeLocationService(
        const LocationFetchResult(
          status: LocationAccessStatus.denied,
          message: 'Ditolak',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(userLocationProvider.notifier)
          .requestGpsLocation();
      expect(result.isGranted, isFalse);
      expect(container.read(userLocationProvider).city, 'Purwokerto');
      expect(container.read(userLocationProvider).isGps, isFalse);
    });
  });

  group('CafeReportRepositoryImpl (offline queue)', () {
    test('stores cafe reports and city requests locally', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = CafeReportRepositoryImpl(prefs: prefs);

      await repo.submitReport(
        const CafeReportInput(
          cafeId: 'cafe-1',
          reportType: CafeReportType.wifiBermasalah,
          note: 'Wi-Fi lambat hari ini',
        ),
      );
      await repo.submitCityRequest(
        const CityRequestInput(
          cityName: 'Malang',
          province: 'Jawa Timur',
          note: 'Area Suhat',
        ),
      );

      final reports = prefs.getStringList(
        CafeReportRepositoryImpl.pendingReportsKey,
      );
      expect(reports, isNotNull);
      expect(reports?.length, 1);
      final decodedReport = jsonDecode(reports?.first ?? '{}') as Map;
      expect(decodedReport['cafe_id'], 'cafe-1');
      expect(decodedReport['report_type'], 'wifi_bermasalah');
      expect(decodedReport['is_resolved'], isFalse);

      final cityRequests = prefs.getStringList(
        CafeReportRepositoryImpl.pendingCityRequestsKey,
      );
      expect(cityRequests, isNotNull);
      expect(cityRequests?.length, 1);
      final decodedCity = jsonDecode(cityRequests?.first ?? '{}') as Map;
      expect(decodedCity['city_name'], 'Malang');
      expect(repo.getPendingQueueCount(), 2);
      expect(await repo.syncPendingQueue(), 0);
    });

    test('validates empty cafeId and short city name', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = CafeReportRepositoryImpl(prefs: prefs);

      await expectLater(
        () => repo.submitReport(
          const CafeReportInput(
            cafeId: '   ',
            reportType: CafeReportType.lainnya,
          ),
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => repo.submitCityRequest(const CityRequestInput(cityName: 'A')),
        throwsArgumentError,
      );
    });

    test(
      'syncPendingQueue replays reports & city requests and retains failures',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final offlineRepo = CafeReportRepositoryImpl(prefs: prefs);

        await offlineRepo.submitReport(
          const CafeReportInput(
            cafeId: 'cafe-ok',
            reportType: CafeReportType.wifiBermasalah,
          ),
        );
        await offlineRepo.submitReport(
          const CafeReportInput(
            cafeId: 'cafe-fail',
            reportType: CafeReportType.lainnya,
          ),
        );
        await offlineRepo.submitCityRequest(
          const CityRequestInput(cityName: 'Semarang'),
        );

        final badList = List<String>.of(
          prefs.getStringList(CafeReportRepositoryImpl.pendingReportsKey) ??
              const [],
        )..add('not-json');
        await prefs.setStringList(
          CafeReportRepositoryImpl.pendingReportsKey,
          badList,
        );

        final syncRepo = CafeReportRepositoryImpl(
          prefs: prefs,
          remoteInsertOverride: (table, payload) async {
            if (table == 'cafe_reports' && payload['cafe_id'] == 'cafe-fail') {
              throw Exception('Server timeout');
            }
          },
        );

        final synced = await syncRepo.syncPendingQueue();
        expect(synced, 2);
        expect(syncRepo.getPendingQueueCount(), 1);
        final remainingReports =
            prefs.getStringList(CafeReportRepositoryImpl.pendingReportsKey) ??
            const [];
        expect(remainingReports.length, 1);
        expect(
          (jsonDecode(remainingReports.first) as Map)['cafe_id'],
          'cafe-fail',
        );
      },
    );
  });
}
