import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/core/theme/theme_mode_provider.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';

void main() {
  group('ThemeModeNotifier', () {
    test('defaults to ThemeMode.system and persists manual changes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(prefs.getString(appThemeModeKey), 'dark');

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(prefs.getString(appThemeModeKey), 'light');

      final restarted = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(restarted.dispose);
      expect(restarted.read(themeModeProvider), ThemeMode.light);
    });

    test('falls back safely to ThemeMode.system for invalid stored value', () {
      expect(ThemeModeNotifier.parseThemeMode('unknown'), ThemeMode.system);
      expect(ThemeModeNotifier.parseThemeMode(null), ThemeMode.system);
      expect(ThemeModeNotifier.parseThemeMode('DARK'), ThemeMode.dark);
    });
  });
}
