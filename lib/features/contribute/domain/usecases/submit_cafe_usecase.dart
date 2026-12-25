import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/contribute_repository.dart';
import 'package:spot_wfc/features/contribute/domain/utils/google_maps_url_parser.dart';

/// Raised when user-supplied cafe contribution data fails domain validation.
class SubmissionValidationException implements Exception {
  const SubmissionValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validates and submits a new WFC spot contribution (PRD Section 3.1 & 4.2).
/// Pure Dart — must not import Flutter.
class SubmitCafeUseCase {
  const SubmitCafeUseCase(this._repository);

  static const int maxPhotos = 3;
  static const int maxPhotoSizeBytes = 2097152; // 2 MB matching Storage bucket
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final ContributeRepository _repository;

  Future<ContributionRecord> call(CafeSubmissionInput input) async {
    final cleanName = input.name.trim();
    if (cleanName.length < 2) {
      throw const SubmissionValidationException(
        'Nama kafe minimal 2 karakter.',
      );
    }

    final cleanAddress = input.address.trim();
    if (cleanAddress.length < 5) {
      throw const SubmissionValidationException(
        'Alamat atau patokan minimal 5 karakter.',
      );
    }

    final cleanCity = input.city.trim();
    if (cleanCity.length < 2) {
      throw const SubmissionValidationException(
        'Nama kota minimal 2 karakter.',
      );
    }

    if (input.minPrice < 0) {
      throw const SubmissionValidationException(
        'Harga minimum tidak boleh bernilai negatif.',
      );
    }

    if (input.lat < -90 ||
        input.lat > 90 ||
        input.lng < -180 ||
        input.lng > 180) {
      throw const SubmissionValidationException(
        'Koordinat lokasi berada di luar rentang valid.',
      );
    }

    final cleanUrl = _normalizeOptionalUrl(input.googleMapsUrl);
    if (cleanUrl != null &&
        !GoogleMapsUrlParser.isValidGoogleMapsUrl(cleanUrl)) {
      throw const SubmissionValidationException(
        'Gunakan tautan HTTPS Google Maps yang valid (mis. maps.app.goo.gl).',
      );
    }

    if (input.photos.length > maxPhotos) {
      throw const SubmissionValidationException(
        'Maksimal 3 foto yang dapat diunggah per spot.',
      );
    }

    for (final photo in input.photos) {
      if (photo.sizeInBytes == 0) {
        throw const SubmissionValidationException(
          'Salah satu file foto kosong atau rusak.',
        );
      }
      if (photo.sizeInBytes > maxPhotoSizeBytes) {
        throw const SubmissionValidationException(
          'Ukuran setiap foto maksimal 2 MB setelah kompresi.',
        );
      }
      final ext = _extractExtension(photo.fileName);
      if (!allowedExtensions.contains(ext)) {
        throw const SubmissionValidationException(
          'Format foto harus berupa JPG, PNG, atau WebP.',
        );
      }
    }

    final sanitizedInput = CafeSubmissionInput(
      name: cleanName,
      address: cleanAddress,
      city: cleanCity,
      lat: input.lat,
      lng: input.lng,
      googleMapsUrl: cleanUrl,
      minPrice: input.minPrice,
      outletStatus: input.outletStatus,
      wifiSpeed: input.wifiSpeed,
      noiseLevel: input.noiseLevel,
      openingHours: Map<String, String>.unmodifiable(input.openingHours),
      facilities: Set.unmodifiable(input.facilities),
      photos: List<PickedPhoto>.unmodifiable(input.photos),
    );

    return _repository.submitCafe(sanitizedInput);
  }

  static String? _normalizeOptionalUrl(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _extractExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == fileName.length - 1) {
      return '';
    }
    return fileName.substring(dotIndex + 1).trim().toLowerCase();
  }
}
