import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/contribute_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Uploads compressed photos to Supabase Storage (`cafe-photos`) and submits
/// new spots via the atomic `submit_cafe_contribution` RPC (forcing `pending`
/// status). Falls back to a local offline queue in [SharedPreferences] when
/// Supabase is unconfigured or unreachable.
class ContributeRepositoryImpl implements ContributeRepository {
  const ContributeRepositoryImpl({required this.prefs, this.client});

  static const String storageBucket = 'cafe-photos';
  static const String pendingSubmissionsKey = 'pending_cafe_submissions';
  static const String localSubmissionsKey = 'local_submitted_cafes';

  final SharedPreferences prefs;
  final SupabaseClient? client;

  @override
  Future<ContributionRecord> submitCafe(CafeSubmissionInput input) async {
    final now = DateTime.now();
    final supabase = client;

    if (supabase != null) {
      try {
        final photoUrls = await _uploadPhotos(supabase, input.photos, now);
        final response = await supabase.rpc<dynamic>(
          'submit_cafe_contribution',
          params: <String, dynamic>{
            'cafe_name': input.name,
            'cafe_address': input.address,
            'cafe_city': input.city,
            'cafe_lat': input.lat,
            'cafe_lng': input.lng,
            'cafe_google_maps_url': input.googleMapsUrl,
            'cafe_min_price': input.minPrice,
            'cafe_outlet_status': input.outletStatus.value,
            'cafe_wifi_speed': input.wifiSpeed.value,
            'cafe_noise_level': input.noiseLevel.value,
            'cafe_opening_hours': input.openingHours,
            'cafe_photos': photoUrls,
            'cafe_facility_slugs': input.facilities.map((f) => f.slug).toList(),
          },
        );
        final record = ContributionRecord(
          id: response?.toString() ?? 'pending-${now.millisecondsSinceEpoch}',
          name: input.name,
          city: input.city,
          submittedAt: now,
          status: ContributionStatus.submittedOnline,
          photoCount: input.photos.length,
        );
        await _saveLocalRecord(record);
        return record;
      } on Exception {
        // Fallback to local queue so contribution is preserved offline.
      }
    }

    final localId = 'local-${now.millisecondsSinceEpoch}';
    final queuedPayload = <String, dynamic>{
      'id': localId,
      'name': input.name,
      'address': input.address,
      'city': input.city,
      'lat': input.lat,
      'lng': input.lng,
      'google_maps_url': input.googleMapsUrl,
      'min_price': input.minPrice,
      'outlet_status': input.outletStatus.value,
      'wifi_speed': input.wifiSpeed.value,
      'noise_level': input.noiseLevel.value,
      'opening_hours': input.openingHours,
      'facilities': input.facilities.map((f) => f.slug).toList(),
      'photo_count': input.photos.length,
      'status': 'pending',
      'created_at': now.toIso8601String(),
    };
    await _appendJsonEntry(pendingSubmissionsKey, queuedPayload);

    final record = ContributionRecord(
      id: localId,
      name: input.name,
      city: input.city,
      submittedAt: now,
      status: ContributionStatus.queuedOffline,
      photoCount: input.photos.length,
    );
    await _saveLocalRecord(record);
    return record;
  }

  @override
  List<ContributionRecord> loadLocalSubmissions() {
    final rawList = prefs.getStringList(localSubmissionsKey) ?? const [];
    final records = <ContributionRecord>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          records.add(ContributionRecord.fromJson(decoded));
        } else if (decoded is Map) {
          records.add(
            ContributionRecord.fromJson(Map<String, dynamic>.from(decoded)),
          );
        }
      } on FormatException {
        // Ignore malformed local history entries safely.
      }
    }
    records.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List<ContributionRecord>.unmodifiable(records);
  }

  Future<List<String>> _uploadPhotos(
    SupabaseClient supabase,
    List<PickedPhoto> photos,
    DateTime timestamp,
  ) async {
    final urls = <String>[];
    final bucket = supabase.storage.from(storageBucket);

    for (var i = 0; i < photos.length; i++) {
      final photo = photos[i];
      final ext = _safeExtension(photo.fileName);
      final path = 'pending/${timestamp.millisecondsSinceEpoch}_$i.$ext';
      await bucket.uploadBinary(
        path,
        photo.bytes,
        fileOptions: FileOptions(contentType: photo.mimeType, upsert: false),
      );
      urls.add(bucket.getPublicUrl(path));
    }
    return urls;
  }

  Future<void> _saveLocalRecord(ContributionRecord record) {
    return _appendJsonEntry(localSubmissionsKey, record.toJson());
  }

  Future<void> _appendJsonEntry(String key, Map<String, dynamic> entry) async {
    final existing = List<String>.of(prefs.getStringList(key) ?? const []);
    existing.add(jsonEncode(entry));
    await prefs.setStringList(key, existing);
  }

  static String _safeExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == fileName.length - 1) {
      return 'jpg';
    }
    final ext = fileName.substring(dotIndex + 1).trim().toLowerCase();
    if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
      return ext;
    }
    return 'jpg';
  }
}
