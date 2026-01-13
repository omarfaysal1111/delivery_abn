import '../../core/utils/result.dart';

abstract class CameraRepository {
  Future<Result<String>> takePhoto();
  Future<Result<void>> requestCameraPermission();
}

