part of 'camera_bloc.dart';

abstract class CameraState extends Equatable {
  const CameraState();

  @override
  List<Object> get props => [];
}

class CameraInitial extends CameraState {}

class CameraLoading extends CameraState {}

class PhotoTaken extends CameraState {
  final String photoPath;

  const PhotoTaken(this.photoPath);

  @override
  List<Object> get props => [photoPath];
}

class CameraPermissionGranted extends CameraState {}

class CameraError extends CameraState {
  final String message;

  const CameraError(this.message);

  @override
  List<Object> get props => [message];
}

