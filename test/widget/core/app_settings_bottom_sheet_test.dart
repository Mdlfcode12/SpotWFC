import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/core/theme/theme_mode_provider.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/explore/data/repositories/cafe_report_repository_impl.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

void main() {
  testWidgets(
    'opens settings sheet, switches theme mode, checks queue, and opens privacy dialog',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        locationOnboardingCompletedKey: true,
        CafeReportRepositoryImpl.pendingReportsKey: ['{"cafe_id":"c1"}'],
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

      await tester.tap(find.byTooltip('Pengaturan'));
      await tester.pumpAndSettle();

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('1 data menunggu sinkronisasi'), findsOneWidget);

      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(prefs.getString(appThemeModeKey), 'dark');

      await tester.tap(find.text('Terang'));
      await tester.pumpAndSettle();
      expect(prefs.getString(appThemeModeKey), 'light');

      await tester.tap(find.text('Ikuti Sistem'));
      await tester.pumpAndSettle();
      expect(prefs.getString(appThemeModeKey), 'system');

      // Tapping Sinkronkan offline shows honest feedback snackbar.
      await tester.tap(find.text('Sinkronkan'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Koneksi Supabase belum aktif. Antrean tetap aman tersimpan lokal.',
        ),
        findsOneWidget,
      );

      // Open Privacy Policy dialog.
      await tester.tap(find.text('Kebijakan Privasi'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('SpotWFC dirancang tanpa akun & tanpa login'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
    },
  );
}
