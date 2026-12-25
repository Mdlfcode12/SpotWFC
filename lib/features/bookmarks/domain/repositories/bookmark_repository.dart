/// Pure Dart contract for offline-first local cafe bookmarks (no account).
abstract interface class BookmarkRepository {
  Set<String> loadBookmarkedIds();

  Future<void> saveBookmarkedIds(Set<String> ids);

  Future<Set<String>> toggleBookmark(String cafeId);
}
