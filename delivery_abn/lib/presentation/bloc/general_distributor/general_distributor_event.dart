part of 'general_distributor_bloc.dart';

abstract class GeneralDistributorEvent extends Equatable {
  const GeneralDistributorEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends GeneralDistributorEvent {
  const LoadDashboardEvent();
}

class LoadMaintenanceRequestsEvent extends GeneralDistributorEvent {
  final String? status;
  final bool? unassigned;
  final int page;
  final int perPage;

  const LoadMaintenanceRequestsEvent({
    this.status,
    this.unassigned,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [status, unassigned, page, perPage];
}

class LoadUnassignedRequestsEvent extends GeneralDistributorEvent {
  final int page;
  final int perPage;

  const LoadUnassignedRequestsEvent({
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [page, perPage];
}

class LoadDoneRequestsEvent extends GeneralDistributorEvent {
  final int page;
  final int perPage;

  const LoadDoneRequestsEvent({
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [page, perPage];
}

class LoadMaintenanceRequestDetailEvent extends GeneralDistributorEvent {
  final String requestId;

  const LoadMaintenanceRequestDetailEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class AssignToCityEvent extends GeneralDistributorEvent {
  final String requestId;
  final String cityId;

  const AssignToCityEvent({
    required this.requestId,
    required this.cityId,
  });

  @override
  List<Object> get props => [requestId, cityId];
}

class CreateDeliveryEvent extends GeneralDistributorEvent {
  final String requestId;
  final String deliveryWorkerId;
  final String deliveryDate;
  final String deliveryTime;

  const CreateDeliveryEvent({
    required this.requestId,
    required this.deliveryWorkerId,
    required this.deliveryDate,
    required this.deliveryTime,
  });

  @override
  List<Object> get props => [requestId, deliveryWorkerId, deliveryDate, deliveryTime];
}

class LoadRegionalManagersEvent extends GeneralDistributorEvent {
  const LoadRegionalManagersEvent();
}

class LoadCitiesEvent extends GeneralDistributorEvent {
  const LoadCitiesEvent();
}

class LoadDeliveryOrdersEvent extends GeneralDistributorEvent {
  final String? status;
  final int page;
  final int perPage;

  const LoadDeliveryOrdersEvent({
    this.status,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [status, page, perPage];
}

class AssignOrderToCityEvent extends GeneralDistributorEvent {
  final String orderId;
  final String cityId;
  final String deliveryType;

  const AssignOrderToCityEvent({
    required this.orderId,
    required this.cityId,
    required this.deliveryType,
  });

  @override
  List<Object> get props => [orderId, cityId, deliveryType];
}

class ResetBlocEvent extends GeneralDistributorEvent {
  const ResetBlocEvent();
}



