import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/core/theme/theme_mode_provider.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/screens/location_permission_screen.dart';
import 'package:spot_wfc/presentation/main_shell_screen.dart';

class SpotWfcApp extends ConsumerWidget {
  const SpotWfcApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasCompletedOnboarding = ref.watch(locationOnboardingProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: hasCompletedOnboarding
          ? const MainShellScreen()
          : const LocationPermissionScreen(),
    );
  }
}
