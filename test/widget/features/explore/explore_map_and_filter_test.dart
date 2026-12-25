import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

void main() {
  testWidgets(
    'supports search, advanced filter modal badge, and List/Map toggle',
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
          child: const SpotWfcApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Advanced Filter bottom sheet and select two filters.
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Filter Lanjutan WFC'), findsOneWidget);

      await tester.tap(find.text('Tiap Meja'));
      final acChip = find.text('AC Indoor');
      await tester.ensureVisible(acChip);
      await tester.pumpAndSettle();
      await tester.tap(acChip);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Terapkan Filter (2)'));
      await tester.pumpAndSettle();

      // Badge count "2" appears on the filter button.
      expect(find.text('2'), findsOneWidget);

      // Search narrows down results to Sudirman spot.
      await tester.enterText(find.byType(TextField), 'Sudirman');
      await tester.pumpAndSettle();
      expect(find.text("Cold 'N Brew Purwokerto (PCC)"), findsOneWidget);

      // Switch to Map View and tap the pin to open Mini Card preview.
      await tester.tap(find.text('Lihat Peta'));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Daftar'), findsOneWidget);

      // Toggle map tile layer style button.
      await tester.tap(find.byIcon(Icons.layers_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Tampilan peta: Detail OSM'), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byIcon(Icons.layers_outlined)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      final pinFinder = find.byKey(
        const ValueKey('map-pin-10000000-0000-4000-8000-000000000004'),
      );
      expect(pinFinder, findsOneWidget);
      await tester.tap(pinFinder);
      await tester.pumpAndSettle();

      expect(find.text("Cold 'N Brew Purwokerto (PCC)"), findsOneWidget);

      // Switch back to List View.
      await tester.tap(find.text('Lihat Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Peta'), findsOneWidget);
    },
  );
}
