import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';
import 'package:spot_wfc/features/explore/domain/repositories/cafe_report_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Submits cafe reports and city requests to Supabase when configured, with an
/// offline local queue in [SharedPreferences] when unconfigured or offline.
class CafeReportRepositoryImpl implements CafeReportRepository {
  const CafeReportRepositoryImpl({required this.prefs, this.client});

  static const String pendingReportsKey = 'pending_cafe_reports';
  static const String pendingCityRequestsKey = 'pending_city_requests';

  final SharedPreferences prefs;
  final SupabaseClient? client;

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
      'created_at': DateTime.now().toIso8601String(),
    });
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
