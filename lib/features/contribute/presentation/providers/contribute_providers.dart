import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/contribute/data/repositories/contribute_repository_impl.dart';
import 'package:spot_wfc/features/contribute/data/services/image_picker_photo_service.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/contribute_repository.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/photo_picker_service.dart';
import 'package:spot_wfc/features/contribute/domain/usecases/submit_cafe_usecase.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) => ImagePickerPhotoService(),
);

final contributeRepositoryProvider = Provider<ContributeRepository>((ref) {
  return ContributeRepositoryImpl(
    prefs: ref.watch(sharedPreferencesProvider),
    client: ref.watch(supabaseClientProvider),
  );
});

final submitCafeUseCaseProvider = Provider<SubmitCafeUseCase>(
  (ref) => SubmitCafeUseCase(ref.watch(contributeRepositoryProvider)),
);

final localSubmissionsProvider =
    NotifierProvider<LocalSubmissionsNotifier, List<ContributionRecord>>(
      LocalSubmissionsNotifier.new,
    );

class LocalSubmissionsNotifier extends Notifier<List<ContributionRecord>> {
  @override
  List<ContributionRecord> build() =>
      ref.watch(contributeRepositoryProvider).loadLocalSubmissions();

  Future<ContributionRecord> submit(CafeSubmissionInput input) async {
    final record = await ref.read(submitCafeUseCaseProvider)(input);
    state = ref.read(contributeRepositoryProvider).loadLocalSubmissions();
    return record;
  }

  Future<int> syncPending() async {
    final synced = await ref
        .read(contributeRepositoryProvider)
        .syncPendingSubmissions();
    state = ref.read(contributeRepositoryProvider).loadLocalSubmissions();
    return synced;
  }
}
