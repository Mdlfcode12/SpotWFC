import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/bookmarks/domain/repositories/bookmark_repository.dart';

/// Offline-first bookmark storage backed by [SharedPreferences].
class BookmarkRepositoryImpl implements BookmarkRepository {
  const BookmarkRepositoryImpl(this._prefs);

  static const String storageKey = 'bookmarked_cafe_ids';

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
    if (!updated.remove(cafeId)) {
      updated.add(cafeId);
    }
    await saveBookmarkedIds(updated);
    return Set<String>.unmodifiable(updated);
  }
}
