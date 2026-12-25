import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/features/explore/domain/entities/user_location.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';
import 'package:spot_wfc/features/explore/presentation/widgets/city_picker_bottom_sheet.dart';

/// Cold-start Location Permission Prompt screen (PRD Section 4.2).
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
    await ref.read(locationOnboardingProvider.notifier).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final feedback = _statusMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 144,
                height: 144,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.local_cafe_rounded,
                      size: 62,
                      color: AppColors.primary.withValues(alpha: 0.9),
                    ),
                    Positioned(
                      right: 26,
                      bottom: 28,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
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
              ),
              const SizedBox(height: 32),
              Text(
                'Temukan Spot WFC Terdekat',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Izinkan akses lokasi agar SpotWFC bisa menampilkan kafe '
                'ramah kerja terdekat di sekitarmu secara instan.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              if (feedback != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.moderateBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        feedback,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.moderateForeground,
                          fontSize: 13,
                        ),
                      ),
                      if (_showSettingsAction) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => ref
                              .read(locationServiceProvider)
                              .openLocationSettings(),
                          icon: const Icon(Icons.settings_outlined, size: 18),
                          label: const Text('Buka Pengaturan Lokasi'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _handleRequestPermission,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(
                    _isLoading ? 'Mendeteksi Lokasi...' : 'Izinkan Lokasi',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _isLoading ? null : _handleManualCity,
                child: const Text('Pilih Kota Manual'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
