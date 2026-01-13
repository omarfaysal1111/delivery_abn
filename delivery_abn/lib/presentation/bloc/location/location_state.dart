part of 'location_bloc.dart';

abstract class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object> get props => [];
}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationLoaded extends LocationState {
  final Location location;

  const LocationLoaded(this.location);

  @override
  List<Object> get props => [location];
}

class LocationUpdated extends LocationState {
  final Location location;

  const LocationUpdated(this.location);

  @override
  List<Object> get props => [location];
}

class LocationPermissionGranted extends LocationState {}

class LocationTrackingStarted extends LocationState {}

class LocationTrackingStopped extends LocationState {}

class LocationError extends LocationState {
  final String message;

  const LocationError(this.message);

  @override
  List<Object> get props => [message];
}

