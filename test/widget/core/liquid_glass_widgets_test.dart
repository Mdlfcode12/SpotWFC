import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_background.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );

  testWidgets(
    'LiquidGlassContainer toggles BackdropFilter based on enableBlur',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              LiquidGlassContainer(
                enableBlur: true,
                padding: EdgeInsets.all(12),
                child: Text('Blurred'),
              ),
              LiquidGlassContainer(
                enableBlur: false,
                isDark: true,
                tintColor: Colors.teal,
                showShadow: false,
                child: Text('Fast'),
              ),
              LiquidGlassContainer(
                enableBlur: true,
                shape: BoxShape.circle,
                child: Icon(Icons.star_rounded),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Blurred'), findsOneWidget);
      expect(find.text('Fast'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNWidgets(2));
    },
  );

  testWidgets('LiquidGlassBackground renders ambient backdrop and child', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const LiquidGlassBackground(child: Text('Content'))),
    );

    expect(find.text('Content'), findsOneWidget);
    expect(find.byType(RepaintBoundary), findsWidgets);
  });

  testWidgets('LiquidGlassIconButton handles tap and loading state', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        LiquidGlassIconButton(
          icon: const Icon(Icons.share_rounded),
          tooltip: 'Bagikan',
          onPressed: () => tapped = true,
        ),
      ),
    );

    expect(find.byTooltip('Bagikan'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.share_rounded));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      wrap(
        const LiquidGlassIconButton(
          icon: Icon(Icons.my_location_rounded),
          tooltip: 'Lokasi',
          isLoading: true,
          onPressed: null,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('LiquidGlassSheet renders frosted container and child', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const LiquidGlassSheet(
          padding: EdgeInsets.all(16),
          child: Text('Sheet Body'),
        ),
      ),
    );

    expect(find.text('Sheet Body'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('LiquidGlassAppBarBackground renders frosted surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          height: 56,
          width: 300,
          child: LiquidGlassAppBarBackground(),
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('Liquid Glass primitives render properly in dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          appBar: AppBar(
            title: const Text('Dark Glass'),
            flexibleSpace: const LiquidGlassAppBarBackground(),
          ),
          body: LiquidGlassBackground(
            child: Column(
              children: [
                const LiquidGlassContainer(
                  enableBlur: true,
                  padding: EdgeInsets.all(12),
                  child: Text('Dark Blurred'),
                ),
                const LiquidGlassContainer(
                  enableBlur: false,
                  tintColor: Colors.teal,
                  padding: EdgeInsets.all(12),
                  child: Text('Dark Fast'),
                ),
                LiquidGlassIconButton(
                  icon: const Icon(Icons.bookmark_rounded),
                  tooltip: 'Simpan',
                  onPressed: () {},
                ),
                const LiquidGlassSheet(
                  padding: EdgeInsets.all(12),
                  child: Text('Dark Sheet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Dark Glass'), findsOneWidget);
    expect(find.text('Dark Blurred'), findsOneWidget);
    expect(find.text('Dark Fast'), findsOneWidget);
    expect(find.byTooltip('Simpan'), findsOneWidget);
    expect(find.text('Dark Sheet'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNWidgets(4));
  });
}
