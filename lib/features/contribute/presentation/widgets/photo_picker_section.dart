import 'package:flutter/material.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/core/widgets/liquid_glass_sheet.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/usecases/submit_cafe_usecase.dart';

/// Displays up to 3 selected photo thumbnails with size badges, remove buttons,
/// and an "Add Photo" action card (PRD Section 4.2).
class PhotoPickerSection extends StatelessWidget {
  const PhotoPickerSection({
    super.key,
    required this.photos,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onRemoveAt,
  });

  final List<PickedPhoto> photos;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final ValueChanged<int> onRemoveAt;

  void _showSourceSheet(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: liquidGlassBarrierColor,
      elevation: 0,
      builder: (sheetContext) => LiquidGlassSheet(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: primary),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Otomatis diperkecil & dikompresi'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                onPickGallery();
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: primary),
              title: const Text(
                'Ambil Foto dari Kamera',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Langsung potret area kerja/colokan'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                onPickCamera();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAddMore = photos.length < SubmitCafeUseCase.maxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < photos.length; i++)
              _PhotoThumbnail(photo: photos[i], onRemove: () => onRemoveAt(i)),
            if (canAddMore)
              _AddPhotoTile(
                currentCount: photos.length,
                maxCount: SubmitCafeUseCase.maxPhotos,
                onTap: () => _showSourceSheet(context),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Maksimal ${SubmitCafeUseCase.maxPhotos} foto (JPG/PNG/WebP, maks. '
          '2 MB/foto). Foto dikompresi otomatis sebelum dikirim.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail({required this.photo, required this.onRemove});

  final PickedPhoto photo;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurfaceElevated
        : AppColors.surfaceMuted;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.memory(
                photo.bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.image_outlined,
                    color: mutedColor,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                photo.sizeKbLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Semantics(
              button: true,
              label: 'Hapus foto ${photo.fileName}',
              child: InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xCC1D2421),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({
    required this.currentCount,
    required this.maxCount,
    required this.onTap,
  });

  final int currentCount;
  final int maxCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primarySoft = isDark
        ? AppColors.darkPrimarySoft
        : AppColors.primarySoft;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 96,
          height: 96,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primarySoft.withValues(alpha: 0.9),
                (isDark ? AppColors.darkSurfaceElevated : Colors.white)
                    .withValues(alpha: 0.72),
              ],
            ),
            border: Border.all(
              color: isDark
                  ? AppColors.darkGlassBorder
                  : Colors.white.withValues(alpha: 0.92),
              width: 1.3,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: primary, size: 24),
              const SizedBox(height: 6),
              Text(
                'Tambah Foto\n($currentCount/$maxCount)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
