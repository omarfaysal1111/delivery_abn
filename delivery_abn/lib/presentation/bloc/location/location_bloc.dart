import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/result.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/usecases/location/get_current_location_usecase.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/order_repository.dart';

part 'location_event.dart';
part 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final GetCurrentLocationUseCase getCurrentLocationUseCase;
  final LocationRepository locationRepository;
  final OrderRepository orderRepository;

  LocationBloc({
    required this.getCurrentLocationUseCase,
    required this.locationRepository,
    required this.orderRepository,
  }) : super(LocationInitial()) {
    on<GetCurrentLocationEvent>(_onGetCurrentLocation);
    on<RequestLocationPermissionEvent>(_onRequestPermission);
    on<StartLocationTrackingEvent>(_onStartTracking);
    on<StopLocationTrackingEvent>(_onStopTracking);
    on<SetActiveOrderEvent>(_onSetActiveOrder);
    on<_LocationUpdatedEvent>(_onLocationUpdated);
    on<_LocationErrorEvent>(_onLocationError);
  }

  StreamSubscription<Result<Location>>? _locationSubscription;
  String? _activeOrderId;
  DateTime? _lastLocationSentAt;

  Future<void> _onGetCurrentLocation(
    GetCurrentLocationEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoading());
    
    final result = await getCurrentLocationUseCase();
    
    result.when(
      success: (location) => emit(LocationLoaded(location)),
      error: (failure) => emit(LocationError(failure.message)),
    );
  }

  Future<void> _onRequestPermission(
    RequestLocationPermissionEvent event,
    Emitter<LocationState> emit,
  ) async {
    final result = await locationRepository.requestLocationPermission();
    
    result.when(
      success: (_) => emit(LocationPermissionGranted()),
      error: (failure) => emit(LocationError(failure.message)),
    );
  }

  void _onStartTracking(
    StartLocationTrackingEvent event,
    Emitter<LocationState> emit,
  ) {
    emit(LocationTrackingStarted());
    
    // Cancel existing subscription if any
    _locationSubscription?.cancel();
    
    // Create new subscription
    _locationSubscription = locationRepository.watchLocation().listen(
      (result) {
        result.when(
          success: (location) {
            if (!isClosed) {
              add(_LocationUpdatedEvent(location));
            }
          },
          error: (failure) {
            if (!isClosed) {
              add(_LocationErrorEvent(failure.message));
            }
          },
        );
      },
      onError: (error) {
        if (!isClosed) {
          add(_LocationErrorEvent(error.toString()));
        }
      },
    );
  }

  void _onStopTracking(
    StopLocationTrackingEvent event,
    Emitter<LocationState> emit,
  ) {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _activeOrderId = null;
    _lastLocationSentAt = null;
    emit(LocationTrackingStopped());
  }

  Future<void> _onLocationUpdated(
    _LocationUpdatedEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationUpdated(event.location));

    if (_activeOrderId != null) {
      final now = DateTime.now();
      if (_lastLocationSentAt == null ||
          now.difference(_lastLocationSentAt!).inSeconds >= 60) {
        _lastLocationSentAt = now;
        await orderRepository.updateLocation(
          _activeOrderId!,
          event.location.latitude,
          event.location.longitude,
          accuracy: event.location.accuracy,
          speed: event.location.speed,
          heading: event.location.heading,
        );
      }
    }
  }

  void _onLocationError(
    _LocationErrorEvent event,
    Emitter<LocationState> emit,
  ) {
    emit(LocationError(event.message));
  }

  void _onSetActiveOrder(
    SetActiveOrderEvent event,
    Emitter<LocationState> emit,
  ) {
    _activeOrderId = event.orderId;
    if (event.orderId == null) {
      _lastLocationSentAt = null;
    }
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _activeOrderId = null;
    _lastLocationSentAt = null;
    return super.close();
  }
}

// Private events for internal use
class _LocationUpdatedEvent extends LocationEvent {
  final Location location;
  const _LocationUpdatedEvent(this.location);
  
  @override
  List<Object> get props => [location];
}

class _LocationErrorEvent extends LocationEvent {
  final String message;
  const _LocationErrorEvent(this.message);
  
  @override
  List<Object> get props => [message];
}

