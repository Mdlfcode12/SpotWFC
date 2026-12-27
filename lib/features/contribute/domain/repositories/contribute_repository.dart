import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';

/// Pure Dart contract for submitting community cafe entries and reading local
/// pending submission history.
abstract interface class ContributeRepository {
  Future<ContributionRecord> submitCafe(CafeSubmissionInput input);

  List<ContributionRecord> loadLocalSubmissions();

  int getPendingQueueCount();

  Future<int> syncPendingSubmissions();
}
