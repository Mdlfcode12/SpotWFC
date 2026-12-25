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
    'switches 3 tabs, saves bookmark locally, and opens cafe detail',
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

      // Explore tab shows local Purwokerto spots and quick filters.
      expect(find.text('SpotWFC'), findsOneWidget);
      expect(find.text('Eksplorasi'), findsOneWidget);
      expect(find.text('Tersimpan'), findsOneWidget);
      expect(find.text('Kontribusi'), findsOneWidget);
      expect(find.text('Colokan Banyak'), findsWidgets);

      // Bookmark the first displayed cafe.
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
      await tester.pumpAndSettle();

      // Navigate to Saved tab and verify saved count updated.
      await tester.tap(find.text('Tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('1 spot WFC disimpan lokal'), findsOneWidget);

      // Open detail screen from Saved tab.
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();
      expect(find.text('Rute via Google Maps'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Navigate to Contribute tab placeholder.
      await tester.tap(find.text('Kontribusi'));
      await tester.pumpAndSettle();
      expect(find.text('Kontribusi Spot'), findsOneWidget);
    },
  );

  testWidgets('empty bookmarks screen CTA switches back to Explore tab', (
    tester,
  ) async {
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

    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai Eksplorasi'), findsOneWidget);

    await tester.tap(find.text('Mulai Eksplorasi'));
    await tester.pumpAndSettle();
    expect(find.text('SpotWFC'), findsOneWidget);
  });
}
