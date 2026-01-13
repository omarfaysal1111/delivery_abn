part of 'camera_bloc.dart';

abstract class CameraEvent extends Equatable {
  const CameraEvent();

  @override
  List<Object> get props => [];
}

class TakePhotoEvent extends CameraEvent {
  const TakePhotoEvent();
}

class RequestCameraPermissionEvent extends CameraEvent {
  const RequestCameraPermissionEvent();
}

