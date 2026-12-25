import 'package:flutter/material.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/presentation/main_shell_screen.dart';

class SpotWfcApp extends StatelessWidget {
  const SpotWfcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShellScreen(),
    );
  }
}
