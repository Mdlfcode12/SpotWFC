import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/constants/city_presets.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_container.dart';
import 'package:spot_wfc/core/widgets/selectable_chip.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/usecases/submit_cafe_usecase.dart';
import 'package:spot_wfc/features/contribute/domain/utils/google_maps_url_parser.dart';
import 'package:spot_wfc/features/contribute/presentation/providers/contribute_providers.dart';
import 'package:spot_wfc/features/contribute/presentation/widgets/map_coordinate_picker_screen.dart';
import 'package:spot_wfc/features/contribute/presentation/widgets/pending_history_banner.dart';
import 'package:spot_wfc/features/contribute/presentation/widgets/photo_picker_section.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

/// Full Phase 3 community spot submission screen (PRD Section 4.2, Tab 3).
class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key});

  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _priceController = TextEditingController(text: '20000');
  final _hoursController = TextEditingController(text: '08:00-22:00');
  final _mapsUrlController = TextEditingController();

  double? _selectedLat;
  double? _selectedLng;
  bool _coordFromUrl = false;
  OutletStatus _outletStatus = OutletStatus.banyak;
  WifiSpeed _wifiSpeed = WifiSpeed.kencang;
  NoiseLevel _noiseLevel = NoiseLevel.tenang;
  final Set<FacilityType> _facilities = {};
  final List<PickedPhoto> _photos = [];
  bool _isLocating = false;
  bool _isSubmitting = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    final location = ref.read(userLocationProvider);
    _cityController.text = location.city ?? CityPresets.defaultCity.name;
    _selectedLat = location.lat;
    _selectedLng = location.lng;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _priceController.dispose();
    _hoursController.dispose();
    _mapsUrlController.dispose();
    super.dispose();
  }

  void _onMapsUrlChanged(String raw) {
    final extracted = GoogleMapsUrlParser.extractCoordinates(raw);
    if (extracted != null) {
      setState(() {
        _selectedLat = extracted.lat;
        _selectedLng = extracted.lng;
        _coordFromUrl = true;
      });
    } else if (_coordFromUrl) {
      setState(() => _coordFromUrl = false);
    }
  }

  Future<void> _openMapPicker() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final location = ref.read(userLocationProvider);
    final result = await Navigator.of(context).push<({double lat, double lng})>(
      MaterialPageRoute(
        builder: (_) => MapCoordinatePickerScreen(
          initialLat: _selectedLat ?? location.lat,
          initialLng: _selectedLng ?? location.lng,
        ),
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _selectedLat = result.lat;
      _selectedLng = result.lng;
      _coordFromUrl = false;
    });
  }

  Future<void> _useCurrentGps() async {
    setState(() => _isLocating = true);
    final result = await ref
        .read(locationServiceProvider)
        .requestCurrentLocation();
    if (!mounted) {
      return;
    }
    setState(() => _isLocating = false);

    final location = result.location;
    if (result.isGranted && location != null) {
      setState(() {
        _selectedLat = location.lat;
        _selectedLng = location.lng;
        _coordFromUrl = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Koordinat GPS saat ini berhasil diisi.')),
      );
      return;
    }

    final message = result.message;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _toggleFacility(FacilityType facility) {
    setState(() {
      if (!_facilities.remove(facility)) {
        _facilities.add(facility);
      }
      if (_facilities.contains(FacilityType.open24h)) {
        _hoursController.text = '00:00-24:00';
      } else if (_hoursController.text.trim() == '00:00-24:00') {
        _hoursController.text = '08:00-22:00';
      }
    });
  }

  Future<void> _pickFromGallery() async {
    final remaining = SubmitCafeUseCase.maxPhotos - _photos.length;
    if (remaining <= 0) {
      return;
    }
    final picked = await ref
        .read(photoPickerServiceProvider)
        .pickFromGallery(maxCount: remaining);
    if (!mounted || picked.isEmpty) {
      return;
    }
    setState(() {
      _photos.addAll(picked.take(remaining));
    });
  }

  Future<void> _pickFromCamera() async {
    if (_photos.length >= SubmitCafeUseCase.maxPhotos) {
      return;
    }
    final picked = await ref.read(photoPickerServiceProvider).pickFromCamera();
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _photos.add(picked);
    });
  }

  Map<String, String> _buildWeeklyHours() {
    final value = _facilities.contains(FacilityType.open24h)
        ? '00:00-24:00'
        : (_hoursController.text.trim().isEmpty
              ? '08:00-22:00'
              : _hoursController.text.trim());
    return {
      'senin': value,
      'selasa': value,
      'rabu': value,
      'kamis': value,
      'jumat': value,
      'sabtu': value,
      'minggu': value,
    };
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final lat = _selectedLat;
    final lng = _selectedLng;
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tentukan titik koordinat lokasi kafe terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final parsedPrice = int.tryParse(
      _priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    if (parsedPrice == null || parsedPrice < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan harga minimum yang valid.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final record = await ref
          .read(localSubmissionsProvider.notifier)
          .submit(
            CafeSubmissionInput(
              name: _nameController.text,
              address: _addressController.text,
              city: _cityController.text,
              lat: lat,
              lng: lng,
              googleMapsUrl: _mapsUrlController.text,
              minPrice: parsedPrice,
              outletStatus: _outletStatus,
              wifiSpeed: _wifiSpeed,
              noiseLevel: _noiseLevel,
              openingHours: _buildWeeklyHours(),
              facilities: Set<FacilityType>.of(_facilities),
              photos: List<PickedPhoto>.of(_photos),
            ),
          );
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      await _showSuccessDialog(record);
      if (!mounted) {
        return;
      }
      _resetForm();
    } on SubmissionValidationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim usulan spot. Coba lagi sebentar.'),
        ),
      );
    }
  }

  Future<void> _syncPendingQueue() async {
    final supabase = ref.read(supabaseClientProvider);
    if (supabase == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Koneksi Supabase belum aktif. Antrean tetap aman tersimpan lokal.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSyncing = true);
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim ulang antrean. Coba lagi sebentar.'),
        ),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          totalSynced > 0
              ? '$totalSynced data offline berhasil dikirim ke antrean moderasi!'
              : 'Belum ada data offline yang berhasil dikirim. Coba lagi nanti.',
        ),
      ),
    );
  }

  Future<void> _showSuccessDialog(ContributionRecord record) {
    final isOnline = record.status == ContributionStatus.submittedOnline;
    final offlineMessage = record.photoCount > 0
        ? '"${record.name}" tersimpan lokal dengan status menunggu moderasi '
              '(pending). Catatan: foto hanya bisa diunggah saat koneksi '
              'Supabase aktif.'
        : '"${record.name}" tersimpan lokal dengan status menunggu moderasi '
              '(pending) sampai koneksi Supabase aktif.';
    final goodFg = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkGoodForeground
        : AppColors.goodForeground;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.check_circle_rounded, color: goodFg, size: 40),
        title: const Text('Usulan Spot Diterima!'),
        content: Text(
          isOnline
              ? '"${record.name}" telah dikirim dengan status menunggu '
                    'moderasi (pending) sebelum tampil ke publik.'
              : offlineMessage,
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    final location = ref.read(userLocationProvider);
    _formKey.currentState?.reset();
    _nameController.clear();
    _addressController.clear();
    _cityController.text = location.city ?? CityPresets.defaultCity.name;
    _priceController.text = '20000';
    _hoursController.text = '08:00-22:00';
    _mapsUrlController.clear();
    setState(() {
      _selectedLat = location.lat;
      _selectedLng = location.lng;
      _coordFromUrl = false;
      _outletStatus = OutletStatus.banyak;
      _wifiSpeed = WifiSpeed.kencang;
      _noiseLevel = NoiseLevel.tenang;
      _facilities.clear();
      _photos.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final submissions = ref.watch(localSubmissionsProvider);
    final lat = _selectedLat;
    final lng = _selectedLng;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: const LiquidGlassAppBarBackground(alpha: 0.65),
        title: const Text('Kontribusi Spot'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            128 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (submissions.isNotEmpty) ...[
                PendingHistoryBanner(
                  submissions: submissions,
                  isSyncing: _isSyncing,
                  onRetrySync: _syncPendingQueue,
                ),
                const SizedBox(height: 16),
              ],
              _FormSectionCard(
                title: '1. Identitas & Lokasi Kafe',
                subtitle:
                    'Isi detail spot WFC baru agar mudah ditemukan komunitas.',
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kafe *',
                      hintText: 'Contoh: Kopi Fokus Sudirman',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim().length ?? 0) < 2) {
                        return 'Nama kafe minimal 2 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat / Patokan *',
                      hintText: 'Contoh: Jl. HR Boenyamin No. 12, depan kampus',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim().length ?? 0) < 5) {
                        return 'Alamat atau patokan minimal 5 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Kota *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if ((value?.trim().length ?? 0) < 2) {
                              return 'Minimal 2 karakter.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga Termurah (Rp) *',
                            hintText: '20000',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final digits =
                                value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
                            final parsed = int.tryParse(digits);
                            if (parsed == null || parsed < 0) {
                              return 'Harga tidak valid.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _hoursController,
                    enabled: !_facilities.contains(FacilityType.open24h),
                    decoration: const InputDecoration(
                      labelText: 'Jam Buka Umum (Tiap Hari)',
                      hintText: '08:00-22:00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mapsUrlController,
                    keyboardType: TextInputType.url,
                    onChanged: _onMapsUrlChanged,
                    decoration: const InputDecoration(
                      labelText: 'Tautan Google Maps (Opsional)',
                      hintText: 'https://maps.app.goo.gl/... atau link lengkap',
                      prefixIcon: Icon(Icons.link_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isNotEmpty &&
                          !GoogleMapsUrlParser.isValidGoogleMapsUrl(trimmed)) {
                        return 'Gunakan tautan HTTPS Google Maps yang valid.';
                      }
                      return null;
                    },
                  ),
                  if (_coordFromUrl) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkGoodForeground
                              : AppColors.goodForeground,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Koordinat terdeteksi dari URL',
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkGoodForeground
                                : AppColors.goodForeground,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          (Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.darkPrimarySoft
                                  : AppColors.primarySoft)
                              .withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkGlassBorder
                            : Colors.white.withValues(alpha: 0.88),
                        width: 1.1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 18,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                lat != null && lng != null
                                    ? 'Koordinat: ${lat.toStringAsFixed(5)}, '
                                          '${lng.toStringAsFixed(5)}'
                                    : 'Koordinat belum dipilih',
                                style: textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _openMapPicker,
                                icon: const Icon(Icons.map_outlined, size: 18),
                                label: const Text('Pilih Titik di Peta'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: 'Gunakan GPS Saat Ini',
                              onPressed: _isLocating ? null : _useCurrentGps,
                              icon: _isLocating
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.my_location_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _FormSectionCard(
                title: '2. Parameter Teknis WFC',
                subtitle: 'Pilih kondisi nyata agar tidak bikin zonk.',
                children: [
                  Text('Colokan Listrik', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final status in OutletStatus.values)
                        SelectableChip(
                          label: status.shortLabel,
                          selected: _outletStatus == status,
                          onTap: () => setState(() => _outletStatus = status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Kecepatan Wi-Fi', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final speed in WifiSpeed.values)
                        SelectableChip(
                          label: speed.shortLabel,
                          selected: _wifiSpeed == speed,
                          onTap: () => setState(() => _wifiSpeed = speed),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Suasana & Akustik', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final level in NoiseLevel.values)
                        SelectableChip(
                          label: level.shortLabel,
                          selected: _noiseLevel == level,
                          onTap: () => setState(() => _noiseLevel = level),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Fasilitas Pendukung', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final facility in FacilityType.values)
                        SelectableChip(
                          label: facility.label,
                          selected: _facilities.contains(facility),
                          onTap: () => _toggleFacility(facility),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _FormSectionCard(
                title: '3. Foto Spot (Opsional)',
                subtitle:
                    'Tambahkan foto meja kerja, stopkontak, atau suasana ruangan.',
                children: [
                  PhotoPickerSection(
                    photos: _photos,
                    onPickGallery: _pickFromGallery,
                    onPickCamera: _pickFromCamera,
                    onRemoveAt: (index) =>
                        setState(() => _photos.removeAt(index)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isSubmitting
                        ? 'Mengirim Usulan...'
                        : 'Kirim untuk Ditinjau',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Setiap usulan masuk antrean moderasi (pending) sebelum tampil '
                'kepada pengguna lain.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LiquidGlassContainer(
      enableBlur: false,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(subtitle, style: textTheme.bodySmall),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
