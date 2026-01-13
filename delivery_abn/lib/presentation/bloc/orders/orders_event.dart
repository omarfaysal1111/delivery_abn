part of 'orders_bloc.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrdersEvent extends OrdersEvent {
  final String? status;

  const LoadOrdersEvent({this.status});

  @override
  List<Object?> get props => [status];
}

class StartTripEvent extends OrdersEvent {
  final String orderId;

  const StartTripEvent(this.orderId);

  @override
  List<Object> get props => [orderId];
}

class ConfirmArrivalEvent extends OrdersEvent {
  final String orderId;
  final String photoPath;

  const ConfirmArrivalEvent({
    required this.orderId,
    required this.photoPath,
  });

  @override
  List<Object> get props => [orderId, photoPath];
}

