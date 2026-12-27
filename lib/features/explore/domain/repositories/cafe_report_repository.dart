import 'package:spot_wfc/features/explore/domain/entities/cafe_report.dart';

/// Pure Dart contract for submitting community cafe change reports and new
/// city expansion requests.
abstract interface class CafeReportRepository {
  Future<void> submitReport(CafeReportInput input);

  Future<void> submitCityRequest(CityRequestInput input);

  int getPendingQueueCount();

  Future<int> syncPendingQueue();
}
