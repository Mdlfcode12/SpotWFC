import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_report_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Submits cafe reports and city requests to Supabase when configured, with an
/// offline local queue in [SharedPreferences] when unconfigured or offline.
class CafeReportRepositoryImpl implements CafeReportRepository {
  CafeReportRepositoryImpl({
    required this.prefs,
    this.client,
    this.remoteInsertOverride,
  });

  static const String pendingReportsKey = 'pending_cafe_reports';
  static const String pendingCityRequestsKey = 'pending_city_requests';
  static bool _syncInFlight = false;
  static int _idSequence = 0;

  final SharedPreferences prefs;
  final SupabaseClient? client;
  final Future<void> Function(String table, Map<String, dynamic> payload)?
  remoteInsertOverride;

  @override
  Future<void> submitReport(CafeReportInput input) async {
    final trimmedCafeId = input.cafeId.trim();
    if (trimmedCafeId.isEmpty) {
      throw ArgumentError.value(input.cafeId, 'cafeId', 'Tidak boleh kosong.');
    }

    final trimmedNote = _normalizeNullableText(input.note);
    final payload = <String, dynamic>{
      'cafe_id': trimmedCafeId,
      'report_type': input.reportType.value,
      'note': trimmedNote,
      'is_resolved': false,
    };

    final supabase = client;
    if (supabase != null) {
      try {
        await supabase.from('cafe_reports').insert(payload);
        return;
      } on Exception {
        // Queue locally so user submission is never silently lost.
      }
    }

    await _enqueueLocal(pendingReportsKey, {
      ...payload,
      'client_id':
          'rep-${DateTime.now().microsecondsSinceEpoch}-${++_idSequence}',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> submitCityRequest(CityRequestInput input) async {
    final trimmedCity = input.cityName.trim();
    if (trimmedCity.length < 2) {
      throw ArgumentError.value(
        input.cityName,
        'cityName',
        'Minimal 2 karakter.',
      );
    }

    final payload = <String, dynamic>{
      'city_name': trimmedCity,
      'province': _normalizeNullableText(input.province),
      'note': _normalizeNullableText(input.note),
    };

    final supabase = client;
    if (supabase != null) {
      try {
        await supabase.from('city_requests').insert(payload);
        return;
      } on Exception {
        // Queue locally so city expansion request is preserved offline.
      }
    }

    await _enqueueLocal(pendingCityRequestsKey, {
      ...payload,
      'client_id':
          'city-${DateTime.now().microsecondsSinceEpoch}-${++_idSequence}',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  int getPendingQueueCount() {
    final reports = (prefs.getStringList(pendingReportsKey) ?? const []).length;
    final cityRequests =
        (prefs.getStringList(pendingCityRequestsKey) ?? const []).length;
    return reports + cityRequests;
  }

  @override
  Future<int> syncPendingQueue() async {
    final supabase = client;
    final insertFn = remoteInsertOverride;
    if (supabase == null && insertFn == null) {
      return 0;
    }
    if (_syncInFlight) {
      return 0;
    }
    _syncInFlight = true;

    try {
      final syncedReports = await _syncTableQueue(
        supabase: supabase,
        insertFn: insertFn,
        key: pendingReportsKey,
        table: 'cafe_reports',
        allowedKeys: const {'cafe_id', 'report_type', 'note', 'is_resolved'},
      );
      final syncedCities = await _syncTableQueue(
        supabase: supabase,
        insertFn: insertFn,
        key: pendingCityRequestsKey,
        table: 'city_requests',
        allowedKeys: const {'city_name', 'province', 'note'},
      );
      return syncedReports + syncedCities;
    } finally {
      _syncInFlight = false;
    }
  }

  Future<int> _syncTableQueue({
    required SupabaseClient? supabase,
    required Future<void> Function(String table, Map<String, dynamic> payload)?
    insertFn,
    required String key,
    required String table,
    required Set<String> allowedKeys,
  }) async {
    final rawQueue = List<String>.of(prefs.getStringList(key) ?? const []);
    if (rawQueue.isEmpty) {
      return 0;
    }

    final syncedRawEntries = <String>{};
    final malformedRawEntries = <String>{};
    var syncedCount = 0;

    for (final raw in rawQueue) {
      Map<String, dynamic>? decoded;
      try {
        final parsed = jsonDecode(raw);
        if (parsed is Map<String, dynamic>) {
          decoded = parsed;
        } else if (parsed is Map) {
          decoded = Map<String, dynamic>.from(parsed);
        }
      } on FormatException {
        malformedRawEntries.add(raw);
        continue;
      }

      if (decoded == null) {
        malformedRawEntries.add(raw);
        continue;
      }

      final payload = <String, dynamic>{
        for (final field in allowedKeys)
          if (decoded.containsKey(field)) field: decoded[field],
      };

      try {
        if (insertFn != null) {
          await insertFn(table, payload);
        } else if (supabase != null) {
          await supabase.from(table).insert(payload);
        }
        syncedCount++;
        syncedRawEntries.add(raw);
      } on Exception {
        // Retain failed entry for retry.
      }
    }

    // Re-read queue before persisting so newly enqueued entries survive.
    final latestQueue = List<String>.of(prefs.getStringList(key) ?? const []);
    final remaining = latestQueue
        .where(
          (raw) =>
              !syncedRawEntries.contains(raw) &&
              !malformedRawEntries.contains(raw),
        )
        .toList();
    await prefs.setStringList(key, remaining);
    return syncedCount;
  }

  Future<void> _enqueueLocal(String key, Map<String, dynamic> entry) async {
    final existing = List<String>.of(prefs.getStringList(key) ?? const []);
    existing.add(jsonEncode(entry));
    await prefs.setStringList(key, existing);
  }

  static String? _normalizeNullableText(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
