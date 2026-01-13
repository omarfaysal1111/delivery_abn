import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/usecases/camera/take_photo_usecase.dart';
import '../../../domain/repositories/camera_repository.dart';

part 'camera_event.dart';
part 'camera_state.dart';

class CameraBloc extends Bloc<CameraEvent, CameraState> {
  final TakePhotoUseCase takePhotoUseCase;
  final CameraRepository cameraRepository;

  CameraBloc({
    required this.takePhotoUseCase,
    required this.cameraRepository,
  }) : super(CameraInitial()) {
    on<TakePhotoEvent>(_onTakePhoto);
    on<RequestCameraPermissionEvent>(_onRequestPermission);
  }

  Future<void> _onTakePhoto(TakePhotoEvent event, Emitter<CameraState> emit) async {
    emit(CameraLoading());
    
    final result = await takePhotoUseCase();
    
    result.when(
      success: (photoPath) => emit(PhotoTaken(photoPath)),
      error: (failure) => emit(CameraError(failure.message)),
    );
  }

  Future<void> _onRequestPermission(
    RequestCameraPermissionEvent event,
    Emitter<CameraState> emit,
  ) async {
    final result = await cameraRepository.requestCameraPermission();
    
    result.when(
      success: (_) => emit(CameraPermissionGranted()),
      error: (failure) => emit(CameraError(failure.message)),
    );
  }
}

