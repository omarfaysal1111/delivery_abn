part of 'location_bloc.dart';

abstract class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object> get props => [];
}

class GetCurrentLocationEvent extends LocationEvent {
  const GetCurrentLocationEvent();
}

class RequestLocationPermissionEvent extends LocationEvent {
  const RequestLocationPermissionEvent();
}

class StartLocationTrackingEvent extends LocationEvent {
  const StartLocationTrackingEvent();
}

class StopLocationTrackingEvent extends LocationEvent {
  const StopLocationTrackingEvent();
}

class SetActiveOrderEvent extends LocationEvent {
  final String? orderId;
  const SetActiveOrderEvent(this.orderId);

  @override
  List<Object> get props => [orderId ?? ''];
}

