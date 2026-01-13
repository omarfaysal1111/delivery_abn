import '../../../core/utils/result.dart';
import '../../repositories/camera_repository.dart';

class TakePhotoUseCase {
  final CameraRepository repository;

  TakePhotoUseCase(this.repository);

  Future<Result<String>> call() async {
    return await repository.takePhoto();
  }
}

