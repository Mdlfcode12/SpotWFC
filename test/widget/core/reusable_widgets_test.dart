import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/core/widgets/cafe_card.dart';
import 'package:spot_wfc/core/widgets/empty_state_view.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/core/widgets/wfc_metric_badge.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );

  const sampleCafe = Cafe(
    id: 'cafe-1',
    name: 'Kopi Ruang Fokus Unsoed',
    address: 'Jl. HR Boenyamin No. 48',
    city: 'Purwokerto',
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4059,
    lng: 109.2478,
    distanceMeters: 650,
    facilities: [FacilityType.acIndoor],
    openingHours: {'senin': '08:00-23:00'},
  );

  testWidgets('WfcMetricBadge renders compact and expanded variants', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            WfcMetricBadge(
              icon: Icons.wifi_rounded,
              label: 'Wi-Fi Kencang',
              tone: WfcMetricTone.good,
            ),
            WfcMetricBadge(
              icon: Icons.power_rounded,
              title: 'Colokan',
              label: 'Banyak',
              tone: WfcMetricTone.moderate,
              expanded: true,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Wi-Fi Kencang'), findsOneWidget);
    expect(find.text('Colokan'), findsOneWidget);
    expect(find.text('Banyak'), findsOneWidget);
  });

  testWidgets('SelectableChip handles tap callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        SelectableChip(
          label: 'Tenang',
          selected: true,
          onTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('Tenang'));
    expect(tapped, isTrue);
  });

  testWidgets('EmptyStateView renders action button when provided', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      wrap(
        EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'Kosong',
          description: 'Tidak ada data',
          actionLabel: 'Reset Filter',
          onAction: () => retried = true,
        ),
      ),
    );

    expect(find.text('Kosong'), findsOneWidget);
    await tester.tap(find.text('Reset Filter'));
    expect(retried, isTrue);
  });

  testWidgets('CafeCard displays info, badges, status, and bookmark toggle', (
    tester,
  ) async {
    var toggled = false;
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: CafeCard(
            cafe: sampleCafe,
            isBookmarked: false,
            onToggleBookmark: () => toggled = true,
            referenceTime: DateTime(2026, 12, 21, 10, 0), // Monday 10:00
          ),
        ),
      ),
    );

    expect(find.text('Kopi Ruang Fokus Unsoed'), findsOneWidget);
    expect(find.text('650 m'), findsOneWidget);
    expect(find.text('Buka'), findsOneWidget);
    expect(find.text('Mulai Rp18rb'), findsOneWidget);
    expect(find.text('Colokan Banyak'), findsOneWidget);
    expect(find.text('Wi-Fi Kencang'), findsOneWidget);
    expect(find.text('Tenang'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
    expect(toggled, isTrue);
  });
}
