import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_report_repository_impl.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

void main() {
  testWidgets(
    'handles unseeded city empty state, city request dialog, and quick filters',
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

      // Open city picker and switch to an unseeded city (Bandung).
      await tester.tap(find.text('Purwokerto'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Area Pencarian'), findsOneWidget);

      await tester.tap(find.text('Bandung'));
      await tester.pumpAndSettle();
      expect(find.text('Area Bandung belum tersedia'), findsOneWidget);

      // Return to Purwokerto using recovery action.
      await tester.tap(find.text('Kembali ke Purwokerto'));
      await tester.pumpAndSettle();
      expect(find.text('Purwokerto'), findsOneWidget);

      // Open city picker -> Request Kota Baru dialog -> validate & submit.
      await tester.tap(find.text('Purwokerto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request Kota Baru'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan minimal 2 karakter.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Kota'),
        'Malang',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Provinsi (Opsional)'),
        'Jawa Timur',
      );
      await tester.tap(find.text('Kirim'));
      await tester.pumpAndSettle();

      final savedRequests = prefs.getStringList(
        CafeReportRepositoryImpl.pendingCityRequestsKey,
      );
      expect(savedRequests?.length, 1);

      // Close city picker sheet by tapping outside (barrier) or back.
      Navigator.of(tester.element(find.text('Pilih Area Pencarian'))).pop();
      await tester.pumpAndSettle();

      // Search with unmatched text -> wait past 300ms debounce -> empty state.
      await tester.enterText(find.byType(TextField), 'TidakAdaKafeXYZ');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada spot yang cocok'), findsOneWidget);

      await tester.tap(find.text('Reset Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada spot yang cocok'), findsNothing);

      // Toggle quick-filter chips deterministically across all hours.
      await tester.tap(find.text('Buka Sekarang').first);
      await tester.pumpAndSettle();
      expect(find.text('Reset Filter'), findsNothing);

      // Clear Open Now before combining WFC metrics so the assertion does not
      // depend on wall-clock time (e.g. after 23:00 WIB).
      await tester.tap(find.text('Buka Sekarang').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Colokan Banyak').first);
      await tester.tap(find.text('Wi-Fi Kencang').first);
      await tester.tap(find.text('Tenang').first);
      await tester.pumpAndSettle();
      expect(find.text('Reset Filter'), findsNothing);
    },
  );
}
