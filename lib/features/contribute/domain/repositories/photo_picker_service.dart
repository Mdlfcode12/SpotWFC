import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';

/// Pure Dart contract for picking and compressing cafe photos on the client.
abstract interface class PhotoPickerService {
  Future<List<PickedPhoto>> pickFromGallery({required int maxCount});

  Future<PickedPhoto?> pickFromCamera();
}
