import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/bookmarks/data/bookmark_repository_impl.dart';

void main() {
  test('toggles and persists bookmarked cafe IDs locally', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = BookmarkRepositoryImpl(prefs);

    expect(repo.loadBookmarkedIds(), isEmpty);

    final afterAdd = await repo.toggleBookmark('cafe-1');
    expect(afterAdd, {'cafe-1'});
    expect(prefs.getStringList(BookmarkRepositoryImpl.storageKey), ['cafe-1']);

    final afterSecondAdd = await repo.toggleBookmark('cafe-2');
    expect(afterSecondAdd, {'cafe-1', 'cafe-2'});

    final afterRemove = await repo.toggleBookmark('cafe-1');
    expect(afterRemove, {'cafe-2'});
    expect(repo.loadBookmarkedIds(), {'cafe-2'});
  });
}
