import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/bookmarks/data/bookmark_repository_impl.dart';
import 'package:spot_wfc/features/bookmarks/domain/repositories/bookmark_repository.dart';

/// Overridden in `main()` (and in tests) with an initialized
/// [SharedPreferences] instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  ),
);

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepositoryImpl(ref.watch(sharedPreferencesProvider)),
);

final bookmarkedIdsProvider =
    NotifierProvider<BookmarkedIdsNotifier, Set<String>>(
      BookmarkedIdsNotifier.new,
    );

class BookmarkedIdsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() =>
      ref.watch(bookmarkRepositoryProvider).loadBookmarkedIds();

  Future<void> toggle(String cafeId) async {
    final repository = ref.read(bookmarkRepositoryProvider);
    state = await repository.toggleBookmark(cafeId);
  }
}
