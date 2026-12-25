import 'package:image_picker/image_picker.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/photo_picker_service.dart';

/// Client-side photo picker using `image_picker` built-in resizing and
/// compression (max 1280px, quality 75) to avoid heavy native compressor
/// plugin conflicts on Android.
class ImagePickerPhotoService implements PhotoPickerService {
  ImagePickerPhotoService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const double _maxDimension = 1280;
  static const int _imageQuality = 75;

  final ImagePicker _picker;

  @override
  Future<List<PickedPhoto>> pickFromGallery({required int maxCount}) async {
    if (maxCount <= 0) {
      return const [];
    }
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: _maxDimension,
        maxHeight: _maxDimension,
        imageQuality: _imageQuality,
        limit: maxCount,
      );
      final selected = files.take(maxCount);
      final photos = <PickedPhoto>[];
      for (final file in selected) {
        photos.add(await _toPickedPhoto(file));
      }
      return List<PickedPhoto>.unmodifiable(photos);
    } on Exception {
      return const [];
    }
  }

  @override
  Future<PickedPhoto?> pickFromCamera() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _maxDimension,
        maxHeight: _maxDimension,
        imageQuality: _imageQuality,
      );
      if (file == null) {
        return null;
      }
      return await _toPickedPhoto(file);
    } on Exception {
      return null;
    }
  }

  static Future<PickedPhoto> _toPickedPhoto(XFile file) async {
    final bytes = await file.readAsBytes();
    final safeName = _ensureAllowedExtension(file.name);
    final mimeType = _mimeTypeForName(safeName);
    return PickedPhoto(bytes: bytes, fileName: safeName, mimeType: mimeType);
  }

  static String _ensureAllowedExtension(String originalName) {
    final trimmed = originalName.trim();
    final dotIndex = trimmed.lastIndexOf('.');
    if (dotIndex > 0 && dotIndex < trimmed.length - 1) {
      final ext = trimmed.substring(dotIndex + 1).toLowerCase();
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        return trimmed;
      }
    }
    final base = trimmed.isEmpty ? 'spot_photo' : trimmed;
    return '$base.jpg';
  }

  static String _mimeTypeForName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }
}
