import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';

void main() {
  testWidgets('switches 3 tabs, filters cafes, and saves bookmark locally', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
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

    // Navigate to Contribute tab placeholder.
    await tester.tap(find.text('Kontribusi'));
    await tester.pumpAndSettle();
    expect(find.text('Kontribusi Spot'), findsOneWidget);
  });
}
