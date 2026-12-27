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
  ContributeRepositoryImpl({
    required this.prefs,
    this.client,
    this.remoteSubmitOverride,
  });

  static const String storageBucket = 'cafe-photos';
  static const String pendingSubmissionsKey = 'pending_cafe_submissions';
  static const String localSubmissionsKey = 'local_submitted_cafes';
  static bool _syncInFlight = false;
  static int _idSequence = 0;

  final SharedPreferences prefs;
  final SupabaseClient? client;
  final Future<void> Function(Map<String, dynamic> params)?
  remoteSubmitOverride;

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
          id:
              response?.toString() ??
              'pending-${now.microsecondsSinceEpoch}-${++_idSequence}',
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

    final localId = 'local-${now.microsecondsSinceEpoch}-${++_idSequence}';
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

  @override
  int getPendingQueueCount() {
    return (prefs.getStringList(pendingSubmissionsKey) ?? const []).length;
  }

  @override
  Future<int> syncPendingSubmissions() async {
    final supabase = client;
    final submitFn = remoteSubmitOverride;
    if (supabase == null && submitFn == null) {
      return 0;
    }
    if (_syncInFlight) {
      return 0;
    }
    _syncInFlight = true;

    try {
      final rawQueue = List<String>.of(
        prefs.getStringList(pendingSubmissionsKey) ?? const [],
      );
      if (rawQueue.isEmpty) {
        return 0;
      }

      final syncedLocalIds = <String>{};
      final malformedRawEntries = <String>{};
      var syncedCount = 0;

      for (final raw in rawQueue) {
        Map<String, dynamic>? payload;
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            payload = decoded;
          } else if (decoded is Map) {
            payload = Map<String, dynamic>.from(decoded);
          }
        } on FormatException {
          malformedRawEntries.add(raw);
          continue;
        }

        if (payload == null) {
          malformedRawEntries.add(raw);
          continue;
        }

        final params = <String, dynamic>{
          'cafe_name': payload['name'],
          'cafe_address': payload['address'],
          'cafe_city': payload['city'],
          'cafe_lat': payload['lat'],
          'cafe_lng': payload['lng'],
          'cafe_google_maps_url': payload['google_maps_url'],
          'cafe_min_price': payload['min_price'],
          'cafe_outlet_status': payload['outlet_status'],
          'cafe_wifi_speed': payload['wifi_speed'],
          'cafe_noise_level': payload['noise_level'],
          'cafe_opening_hours': payload['opening_hours'],
          'cafe_photos': const <String>[],
          'cafe_facility_slugs': payload['facilities'] ?? const <String>[],
        };

        try {
          if (submitFn != null) {
            await submitFn(params);
          } else if (supabase != null) {
            await supabase.rpc<dynamic>(
              'submit_cafe_contribution',
              params: params,
            );
          }
          syncedCount++;
          final localId = payload['id']?.toString();
          if (localId != null && localId.isNotEmpty) {
            syncedLocalIds.add(localId);
          }
        } on Exception {
          // Keep failed entry in queue for retry.
        }
      }

      // Re-read the latest queue so entries enqueued during await are kept.
      final latestQueue = List<String>.of(
        prefs.getStringList(pendingSubmissionsKey) ?? const [],
      );
      final remaining = latestQueue.where((raw) {
        if (malformedRawEntries.contains(raw)) {
          return false;
        }
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            final id = decoded['id']?.toString();
            if (id != null && syncedLocalIds.contains(id)) {
              return false;
            }
          }
        } on FormatException {
          return false;
        }
        return true;
      }).toList();

      await prefs.setStringList(pendingSubmissionsKey, remaining);
      if (syncedLocalIds.isNotEmpty) {
        await _markLocalRecordsSynced(syncedLocalIds);
      }
      return syncedCount;
    } finally {
      _syncInFlight = false;
    }
  }

  Future<void> _markLocalRecordsSynced(Set<String> syncedIds) async {
    final existing = loadLocalSubmissions();
    final updated = <String>[];
    for (final record in existing) {
      final mapped = syncedIds.contains(record.id)
          ? ContributionRecord(
              id: record.id,
              name: record.name,
              city: record.city,
              submittedAt: record.submittedAt,
              status: ContributionStatus.submittedOnline,
              photoCount: record.photoCount,
            )
          : record;
      updated.add(jsonEncode(mapped.toJson()));
    }
    await prefs.setStringList(localSubmissionsKey, updated);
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
