import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Pure Dart contract for offline-first local cafe bookmarks (no account).
abstract interface class BookmarkRepository {
  Set<String> loadBookmarkedIds();

  Future<void> saveBookmarkedIds(Set<String> ids);

  Future<Set<String>> toggleBookmark(String cafeId);

  List<Cafe> loadCachedBookmarkedCafes();

  Future<void> cacheBookmarkedCafe(Cafe cafe);

  Future<void> removeCachedCafe(String cafeId);

  Future<void> syncCachedCafes(List<Cafe> cafes);
}
