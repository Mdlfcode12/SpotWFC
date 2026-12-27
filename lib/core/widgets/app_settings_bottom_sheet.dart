import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/theme/theme_mode_provider.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/contribute/presentation/providers/contribute_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a lightweight iOS Liquid Glass settings sheet for manual theme
/// selection, offline queue retry, and privacy policy access.
Future<void> showAppSettingsBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: liquidGlassBarrierColor,
    elevation: 0,
    builder: (_) => const _AppSettingsBottomSheet(),
  );
}

class _AppSettingsBottomSheet extends ConsumerStatefulWidget {
  const _AppSettingsBottomSheet();

  @override
  ConsumerState<_AppSettingsBottomSheet> createState() =>
      _AppSettingsBottomSheetState();
}

class _AppSettingsBottomSheetState
    extends ConsumerState<_AppSettingsBottomSheet> {
  bool _isSyncing = false;
  String? _syncFeedback;

  Future<void> _syncOfflineQueues() async {
    final supabase = ref.read(supabaseClientProvider);
    if (supabase == null) {
      setState(
        () => _syncFeedback =
            'Koneksi Supabase belum aktif. Antrean tetap aman tersimpan lokal.',
      );
      return;
    }

    setState(() {
      _isSyncing = true;
      _syncFeedback = null;
    });
    var totalSynced = 0;
    try {
      final syncedContributions = await ref
          .read(localSubmissionsProvider.notifier)
          .syncPending();
      final syncedReports = await ref
          .read(cafeReportRepositoryProvider)
          .syncPendingQueue();
      totalSynced = syncedContributions + syncedReports;
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(
        () => _syncFeedback =
            'Gagal menyinkronkan antrean saat ini. Coba lagi nanti.',
      );
      return;
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }

    if (!mounted) {
      return;
    }
    setState(
      () => _syncFeedback = totalSynced > 0
          ? '$totalSynced data offline berhasil disinkronkan!'
          : 'Belum ada data offline yang berhasil dikirim. Coba lagi nanti.',
    );
  }

  Future<void> _showPrivacyDialog() async {
    final hasWebUrl = AppConfig.hasValidPrivacyPolicyUrl;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kebijakan Privasi'),
        content: const Text(
          'SpotWFC dirancang tanpa akun & tanpa login:\n\n'
          '• Lokasi GPS hanya dipakai saat diperlukan untuk menghitung jarak '
          'dan mencari spot WFC di sekitarmu.\n'
          '• Bookmark dan preferensi tema disimpan secara lokal di perangkat.\n'
          '• Usulan spot, laporan kendala, dan permintaan kota hanya dikirim '
          'ke server untuk moderasi saat koneksi aktif.',
        ),
        actions: [
          if (hasWebUrl)
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(AppConfig.privacyPolicyUrl.trim());
                if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
                  return;
                }
                var opened = false;
                try {
                  opened = await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                } on Exception {
                  opened = false;
                }
                if (!opened && dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tidak bisa membuka tautan kebijakan privasi saat ini.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Buka Tautan Web'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final contributePending = ref
        .watch(contributeRepositoryProvider)
        .getPendingQueueCount();
    final reportPending = ref
        .watch(cafeReportRepositoryProvider)
        .getPendingQueueCount();
    final totalPending = contributePending + reportPending;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark
        ? AppColors.darkGlassBorderSubtle
        : AppColors.glassBorderSubtle;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final modFg = isDark
        ? AppColors.darkModerateForeground
        : AppColors.moderateForeground;

    return LiquidGlassSheet(
      maxHeightFactor: 0.85,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text('Pengaturan', style: textTheme.headlineSmall),
                ),
                IconButton(
                  tooltip: 'Tutup pengaturan',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tema Tampilan', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SelectableChip(
                        label: 'Ikuti Sistem',
                        icon: Icons.brightness_auto_rounded,
                        selected: themeMode == ThemeMode.system,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(ThemeMode.system),
                      ),
                      SelectableChip(
                        label: 'Terang',
                        icon: Icons.light_mode_rounded,
                        selected: themeMode == ThemeMode.light,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(ThemeMode.light),
                      ),
                      SelectableChip(
                        label: 'Gelap',
                        icon: Icons.dark_mode_rounded,
                        selected: themeMode == ThemeMode.dark,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(ThemeMode.dark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Antrean Offline', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        totalPending > 0
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                        color: totalPending > 0 ? modFg : primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          totalPending > 0
                              ? '$totalPending data menunggu sinkronisasi'
                              : 'Semua data sudah tersinkronisasi',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      if (totalPending > 0)
                        OutlinedButton(
                          onPressed: _isSyncing ? null : _syncOfflineQueues,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 38),
                          ),
                          child: _isSyncing
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: primary,
                                  ),
                                )
                              : const Text('Sinkronkan'),
                        ),
                    ],
                  ),
                  if (_syncFeedback != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _syncFeedback ?? '',
                      style: textTheme.bodySmall?.copyWith(color: modFg),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Divider(height: 1, color: dividerColor),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.privacy_tip_outlined, color: primary),
                    title: const Text(
                      'Kebijakan Privasi',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Ringkasan penggunaan data lokal & GPS',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _showPrivacyDialog,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.info_outline_rounded, color: primary),
                    title: const Text(
                      'Versi Aplikasi',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      '${AppConfig.appName} v${AppConfig.appVersion}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
