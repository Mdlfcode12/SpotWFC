import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_background.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/city_picker_bottom_sheet.dart';

/// Cold-start Location Permission Prompt screen with iOS Liquid Glass hero
/// styling (PRD Section 4.2).
class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  bool _isLoading = false;
  String? _statusMessage;
  bool _showSettingsAction = false;

  Future<void> _handleRequestPermission() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
      _showSettingsAction = false;
    });

    final result = await ref
        .read(userLocationProvider.notifier)
        .requestGpsLocation();
    if (!mounted) {
      return;
    }

    if (result.isGranted) {
      await ref.read(locationOnboardingProvider.notifier).completeOnboarding();
      return;
    }

    setState(() {
      _isLoading = false;
      _statusMessage = result.message;
      _showSettingsAction =
          result.status == LocationAccessStatus.deniedForever ||
          result.status == LocationAccessStatus.serviceDisabled;
    });
  }

  Future<void> _handleManualCity() async {
    final selectedPreset = await showCityPickerBottomSheet(
      context,
      showGpsOption: false,
    );
    if (selectedPreset == null || !mounted) {
      return;
    }
    await ref.read(userLocationProvider.notifier).selectCity(selectedPreset);
    if (!mounted) {
      return;
    }
    await ref.read(locationOnboardingProvider.notifier).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final feedback = _statusMessage;

    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              children: [
                const Spacer(),
                const _GlassHeroMedallion(),
                const SizedBox(height: 28),
                LiquidGlassContainer(
                  blurSigma: 22,
                  borderRadius: BorderRadius.circular(28),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Temukan Spot WFC Terdekat',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Izinkan akses lokasi agar SpotWFC bisa menampilkan '
                        'kafe ramah kerja terdekat di sekitarmu secara instan.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      if (feedback != null) ...[
                        const SizedBox(height: 18),
                        Builder(
                          builder: (context) {
                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            final modFg = isDark
                                ? AppColors.darkModerateForeground
                                : AppColors.moderateForeground;
                            final modBg = isDark
                                ? AppColors.darkModerateBackground
                                : AppColors.moderateBackground;
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: modBg.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: modFg.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    feedback,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: modFg,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (_showSettingsAction) ...[
                                    const SizedBox(height: 8),
                                    TextButton.icon(
                                      onPressed: () => ref
                                          .read(locationServiceProvider)
                                          .openLocationSettings(),
                                      icon: const Icon(
                                        Icons.settings_outlined,
                                        size: 18,
                                      ),
                                      label: const Text(
                                        'Buka Pengaturan Lokasi',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _isLoading ? null : _handleRequestPermission,
                    icon: _isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded),
                    label: Text(
                      _isLoading ? 'Mendeteksi Lokasi...' : 'Izinkan Lokasi',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _handleManualCity,
                    child: const Text('Pilih Kota Manual'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassHeroMedallion extends StatelessWidget {
  const _GlassHeroMedallion();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;

    return SizedBox(
      width: 164,
      height: 164,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 164,
            height: 164,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [primary.withValues(alpha: 0.22), Colors.transparent],
              ),
            ),
          ),
          LiquidGlassContainer(
            shape: BoxShape.circle,
            blurSigma: 22,
            borderWidth: 1.6,
            padding: const EdgeInsets.all(34),
            child: Icon(Icons.local_cafe_rounded, size: 60, color: primary),
          ),
          Positioned(
            right: 20,
            bottom: 22,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB35D28), AppColors.secondary],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.location_on_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
