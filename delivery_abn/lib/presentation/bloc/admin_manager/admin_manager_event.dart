part of 'admin_manager_bloc.dart';

abstract class AdminManagerEvent extends Equatable {
  const AdminManagerEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends AdminManagerEvent {
  const LoadDashboardEvent();
}

class LoadMaintenanceRequestsEvent extends AdminManagerEvent {
  final String? status;
  final String? region;
  final String? workshop;
  final bool? unassigned;
  final int page;
  final int perPage;

  const LoadMaintenanceRequestsEvent({
    this.status,
    this.region,
    this.workshop,
    this.unassigned,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [status, region, workshop, unassigned, page, perPage];
}

class LoadMaintenanceRequestDetailEvent extends AdminManagerEvent {
  final String requestId;

  const LoadMaintenanceRequestDetailEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class AssignToCityEvent extends AdminManagerEvent {
  final String requestId;
  final String cityId;

  const AssignToCityEvent({
    required this.requestId,
    required this.cityId,
  });

  @override
  List<Object> get props => [requestId, cityId];
}

class LoadDeliveryOrdersEvent extends AdminManagerEvent {
  final String? status;
  final String? deliveryStatus;
  final int page;
  final int perPage;

  const LoadDeliveryOrdersEvent({
    this.status,
    this.deliveryStatus,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [status, deliveryStatus, page, perPage];
}

class LoadUsersEvent extends AdminManagerEvent {
  final String? role;
  final bool? isActive;
  final int page;
  final int perPage;

  const LoadUsersEvent({
    this.role,
    this.isActive,
    this.page = 1,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [role, isActive, page, perPage];
}

class LoadCitiesEvent extends AdminManagerEvent {
  const LoadCitiesEvent();
}

class LoadWorkshopsEvent extends AdminManagerEvent {
  const LoadWorkshopsEvent();
}

class ResetBlocEvent extends AdminManagerEvent {
  const ResetBlocEvent();
}






