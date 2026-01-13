import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_datasource.dart';

class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource dataSource;

  CameraRepositoryImpl({required this.dataSource});

  @override
  Future<Result<String>> takePhoto() async {
    try {
      final photoPath = await dataSource.takePhoto();
      return Success(photoPath);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(CameraFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> requestCameraPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      if (granted) {
        return const Success(null);
      } else {
        return const Error(CameraFailure('Camera permission denied'));
      }
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(CameraFailure(e.toString()));
    }
  }
}

