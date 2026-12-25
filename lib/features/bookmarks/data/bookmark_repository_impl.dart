import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/bookmarks/domain/repositories/bookmark_repository.dart';
import 'package:spot_wfc/features/explore/data/models/cafe_dto.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Offline-first bookmark storage backed by [SharedPreferences], storing both
/// bookmarked IDs and serialized [Cafe] snapshots for offline viewing.
class BookmarkRepositoryImpl implements BookmarkRepository {
  const BookmarkRepositoryImpl(this._prefs);

  static const String storageKey = 'bookmarked_cafe_ids';
  static const String cacheStorageKey = 'bookmarked_cafes_cache';

  final SharedPreferences _prefs;

  @override
  Set<String> loadBookmarkedIds() {
    final stored = _prefs.getStringList(storageKey) ?? const <String>[];
    return Set<String>.unmodifiable(stored);
  }

  @override
  Future<void> saveBookmarkedIds(Set<String> ids) async {
    await _prefs.setStringList(storageKey, ids.toList()..sort());
  }

  @override
  Future<Set<String>> toggleBookmark(String cafeId) async {
    final updated = Set<String>.of(loadBookmarkedIds());
    final removed = updated.remove(cafeId);
    if (!removed) {
      updated.add(cafeId);
    } else {
      await removeCachedCafe(cafeId);
    }
    await saveBookmarkedIds(updated);
    return Set<String>.unmodifiable(updated);
  }

  @override
  List<Cafe> loadCachedBookmarkedCafes() {
    final cacheMap = _readCacheMap();
    final bookmarkedIds = loadBookmarkedIds();
    final cafes = <Cafe>[];

    for (final entry in cacheMap.entries) {
      if (bookmarkedIds.isNotEmpty && !bookmarkedIds.contains(entry.key)) {
        continue;
      }
      final raw = entry.value;
      if (raw is Map<String, dynamic>) {
        cafes.add(CafeDto.fromJson(raw).toEntity());
      } else if (raw is Map) {
        cafes.add(CafeDto.fromJson(Map<String, dynamic>.from(raw)).toEntity());
      }
    }

    return List<Cafe>.unmodifiable(cafes);
  }

  @override
  Future<void> cacheBookmarkedCafe(Cafe cafe) async {
    final cacheMap = _readCacheMap();
    cacheMap[cafe.id] = CafeDto.fromEntity(cafe).toJson();
    await _writeCacheMap(cacheMap);
  }

  @override
  Future<void> removeCachedCafe(String cafeId) async {
    final cacheMap = _readCacheMap();
    if (cacheMap.remove(cafeId) != null) {
      await _writeCacheMap(cacheMap);
    }
  }

  @override
  Future<void> syncCachedCafes(List<Cafe> cafes) async {
    final bookmarkedIds = loadBookmarkedIds();
    final cacheMap = _readCacheMap()
      ..removeWhere((id, _) => !bookmarkedIds.contains(id));

    for (final cafe in cafes) {
      if (bookmarkedIds.contains(cafe.id)) {
        cacheMap[cafe.id] = CafeDto.fromEntity(cafe).toJson();
      }
    }
    await _writeCacheMap(cacheMap);
  }

  Map<String, dynamic> _readCacheMap() {
    final raw = _prefs.getString(cacheStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return <String, dynamic>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.of(decoded);
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      // Corrupt cache should safely fall back to empty map.
    }
    return <String, dynamic>{};
  }

  Future<void> _writeCacheMap(Map<String, dynamic> cacheMap) async {
    await _prefs.setString(cacheStorageKey, jsonEncode(cacheMap));
  }
}
