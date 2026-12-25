import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';
import 'package:spot_wfc/core/services/spot_share_service.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_report_repository_impl.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/cafe_detail_screen.dart';

class _FakeExternalMapLauncher implements ExternalMapLauncher {
  int callCount = 0;
  double? lastLat;
  double? lastLng;

  @override
  Future<bool> openGoogleMaps({
    required double lat,
    required double lng,
    String? googleMapsUrl,
  }) async {
    callCount++;
    lastLat = lat;
    lastLng = lng;
    return true;
  }
}

class _FakeSpotShareService implements SpotShareService {
  _FakeSpotShareService({this.shouldSucceed = true});

  final bool shouldSucceed;
  int callCount = 0;
  String? lastMessage;

  @override
  Future<bool> shareToWhatsApp(String message) async {
    callCount++;
    lastMessage = message;
    return shouldSucceed;
  }
}

void main() {
  const sampleCafe = Cafe(
    id: '10000000-0000-4000-8000-000000000001',
    name: 'Kopi Ruang Fokus Unsoed',
    address: 'Jl. HR Boenyamin No. 48, Bancarkembar',
    city: 'Purwokerto',
    googleMapsUrl:
        'https://www.google.com/maps/search/?api=1&query=-7.4059,109.2478',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4059,
    lng: 109.2478,
    distanceMeters: 650,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {
      'senin': '08:00-23:00',
      'selasa': '08:00-23:00',
      'rabu': '08:00-23:00',
      'kamis': '08:00-23:00',
      'jumat': '08:00-23:00',
      'sabtu': '09:00-23:30',
      'minggu': 'tutup',
    },
  );

  testWidgets(
    'renders detail blocks, expands hours, submits report, and launches Maps',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final launcher = _FakeExternalMapLauncher();
      final shareService = _FakeSpotShareService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableMapTilesProvider.overrideWithValue(false),
            externalMapLauncherProvider.overrideWithValue(launcher),
            spotShareServiceProvider.overrideWithValue(shareService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: CafeDetailScreen(
              cafe: sampleCafe,
              referenceTime: DateTime(2026, 12, 21, 10, 0), // Monday
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kopi Ruang Fokus Unsoed'), findsOneWidget);
      expect(find.text('Buka Sekarang'), findsOneWidget);
      expect(find.text('Termurah Rp18.000'), findsOneWidget);

      // Share to WhatsApp while photo header sliver is still visible.
      await tester.tap(find.byIcon(Icons.share_rounded));
      await tester.pumpAndSettle();
      expect(shareService.callCount, 1);
      expect(shareService.lastMessage, contains('Kopi Ruang Fokus Unsoed'));

      // Expand weekly schedule.
      await tester.tap(find.text('Hari ini: 08:00 - 23:00'));
      await tester.pumpAndSettle();
      expect(find.text('Senin'), findsOneWidget);
      expect(find.text('Minggu'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);

      // Scroll to verify facilities section.
      final detailScrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('AC Indoor'),
        150,
        scrollable: detailScrollable,
      );
      expect(find.text('AC Indoor'), findsOneWidget);
      expect(find.text('Musala'), findsOneWidget);

      // Toggle bookmark.
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

      // Launch Google Maps deep-link.
      await tester.tap(find.text('Rute via Google Maps'));
      await tester.pumpAndSettle();
      expect(launcher.callCount, 1);
      expect(launcher.lastLat, -7.4059);
      expect(launcher.lastLng, 109.2478);

      // Scroll to report button and submit a change report.
      final reportButton = find.text('Ada info yang berubah? Laporkan di sini');
      await tester.scrollUntilVisible(
        reportButton,
        200,
        scrollable: detailScrollable,
      );
      await tester.tap(reportButton);
      await tester.pumpAndSettle();

      expect(find.text('Laporkan Perubahan Info'), findsOneWidget);
      await tester.tap(find.text('Wi-Fi Bermasalah / Berubah'));
      await tester.tap(find.text('Kirim Laporan'));
      await tester.pumpAndSettle();

      final savedReports = prefs.getStringList(
        CafeReportRepositoryImpl.pendingReportsKey,
      );
      expect(savedReports, isNotNull);
      expect(savedReports?.length, 1);
    },
  );

  testWidgets('falls back to clipboard when WhatsApp share cannot launch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final shareService = _FakeSpotShareService(shouldSucceed: false);
    String? copiedText;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<Object?, Object?>?;
            copiedText = args?['text'] as String?;
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          enableMapTilesProvider.overrideWithValue(false),
          spotShareServiceProvider.overrideWithValue(shareService),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: CafeDetailScreen(
            cafe: sampleCafe,
            referenceTime: DateTime(2026, 12, 21, 10, 0),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.share_rounded));
    await tester.pumpAndSettle();

    expect(shareService.callCount, 1);
    expect(copiedText, contains('Kopi Ruang Fokus Unsoed'));
    expect(find.text('Info spot & tautan peta disalin!'), findsOneWidget);
  });
}
