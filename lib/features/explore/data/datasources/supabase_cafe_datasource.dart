import 'package:spot_wfc/features/explore/data/models/cafe_dto.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe_filter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote datasource backed by Supabase PostgreSQL + PostGIS RPC.
class SupabaseCafeDataSource {
  const SupabaseCafeDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Cafe>> getNearbyCafes({
    required double userLat,
    required double userLng,
    int radiusMeters = 5000,
    CafeFilter filter = const CafeFilter(),
    String? city,
  }) async {
    final trimmedQuery = filter.searchQuery.trim();
    final trimmedCity = city?.trim();

    final params = <String, dynamic>{
      'user_lat': userLat,
      'user_lng': userLng,
      'radius_meters': radiusMeters,
      'filter_outlet': filter.outletStatus?.value,
      'filter_wifi': filter.wifiSpeed?.value,
      'filter_noise': filter.noiseLevel?.value,
      'max_price': filter.maxPrice,
      'required_facilities': filter.requiredFacilities.isEmpty
          ? null
          : filter.requiredFacilities.map((f) => f.slug).toList(),
      'search_query': trimmedQuery.isEmpty ? null : trimmedQuery,
      'filter_city': (trimmedCity == null || trimmedCity.isEmpty)
          ? null
          : trimmedCity,
    };

    final response = await _client.rpc<List<dynamic>>(
      'get_nearby_cafes',
      params: params,
    );

    return response
        .whereType<Map<String, dynamic>>()
        .map((item) => CafeDto.fromJson(item).toEntity())
        .toList();
  }

  Future<List<Cafe>> getCafesByIds(
    List<String> ids, {
    required double userLat,
    required double userLng,
  }) async {
    if (ids.isEmpty) {
      return const [];
    }

    // Fetch via wide-radius RPC and filter client-side to reuse PostGIS
    // ST_Distance and facility aggregation cleanly without N+1 queries.
    final nearby = await getNearbyCafes(
      userLat: userLat,
      userLng: userLng,
      radiusMeters: 500000,
    );
    final idSet = ids.toSet();
    return nearby.where((cafe) => idSet.contains(cafe.id)).toList();
  }
}
