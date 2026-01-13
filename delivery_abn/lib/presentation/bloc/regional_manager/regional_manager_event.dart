part of 'regional_manager_bloc.dart';

abstract class RegionalManagerEvent extends Equatable {
  const RegionalManagerEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends RegionalManagerEvent {
  const LoadDashboardEvent();
}

class LoadMaintenanceRequestsEvent extends RegionalManagerEvent {
  final String? status;
  final int page;
  final int perPage;

  const LoadMaintenanceRequestsEvent({
    this.status,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [status, page, perPage];
}

class LoadAssignedRequestsEvent extends RegionalManagerEvent {
  final int page;
  final int perPage;

  const LoadAssignedRequestsEvent({
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [page, perPage];
}

class LoadDoneRequestsEvent extends RegionalManagerEvent {
  final int page;
  final int perPage;

  const LoadDoneRequestsEvent({
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [page, perPage];
}

class LoadMaintenanceRequestDetailEvent extends RegionalManagerEvent {
  final String requestId;

  const LoadMaintenanceRequestDetailEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class AssignToWorkshopEvent extends RegionalManagerEvent {
  final String requestId;
  final String workshopId;

  const AssignToWorkshopEvent({
    required this.requestId,
    required this.workshopId,
  });

  @override
  List<Object> get props => [requestId, workshopId];
}

class CreateDeliveryEvent extends RegionalManagerEvent {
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

class LoadDeliveryOrdersEvent extends RegionalManagerEvent {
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

class AssignToWorkerEvent extends RegionalManagerEvent {
  final String orderId;
  final String deliveryId;
  final String workerId;
  final String deliveryDate;
  final String deliveryTime;

  const AssignToWorkerEvent({
    required this.orderId,
    required this.deliveryId,
    required this.workerId,
    required this.deliveryDate,
    required this.deliveryTime,
  });

  @override
  List<Object> get props => [orderId, deliveryId, workerId, deliveryDate, deliveryTime];
}

class LoadWorkshopsEvent extends RegionalManagerEvent {
  const LoadWorkshopsEvent();
}

class LoadDeliveryWorkersEvent extends RegionalManagerEvent {
  const LoadDeliveryWorkersEvent();
}

class ResetBlocEvent extends RegionalManagerEvent {
  const ResetBlocEvent();
}


