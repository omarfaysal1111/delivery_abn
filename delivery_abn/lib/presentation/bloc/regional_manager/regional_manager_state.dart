part of 'regional_manager_bloc.dart';

abstract class RegionalManagerState extends Equatable {
  const RegionalManagerState();

  @override
  List<Object?> get props => [];
}

class RegionalManagerInitial extends RegionalManagerState {}

class RegionalManagerLoading extends RegionalManagerState {}

class DashboardLoaded extends RegionalManagerState {
  final DashboardStats stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class MaintenanceRequestsLoaded extends RegionalManagerState {
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const MaintenanceRequestsLoaded({
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [requests, hasMore, currentPage];
}

class AssignedRequestsLoaded extends RegionalManagerState {
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const AssignedRequestsLoaded({
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [requests, hasMore, currentPage];
}

class DoneRequestsLoaded extends RegionalManagerState {
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const DoneRequestsLoaded({
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [requests, hasMore, currentPage];
}

class MaintenanceRequestDetailLoaded extends RegionalManagerState {
  final MaintenanceRequest request;

  const MaintenanceRequestDetailLoaded(this.request);

  @override
  List<Object> get props => [request];
}

class WorkshopAssigned extends RegionalManagerState {
  final MaintenanceRequest request;

  const WorkshopAssigned(this.request);

  @override
  List<Object> get props => [request];
}

class DeliveryCreated extends RegionalManagerState {
  final Order order;

  const DeliveryCreated(this.order);

  @override
  List<Object> get props => [order];
}

class DeliveryOrdersLoaded extends RegionalManagerState {
  final List<Order> orders;
  final bool hasMore;
  final int currentPage;

  const DeliveryOrdersLoaded({
    required this.orders,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [orders, hasMore, currentPage];
}

class WorkerAssigned extends RegionalManagerState {
  final Order order;

  const WorkerAssigned(this.order);

  @override
  List<Object> get props => [order];
}

class WorkshopsLoaded extends RegionalManagerState {
  final List<Workshop> workshops;

  const WorkshopsLoaded(this.workshops);

  @override
  List<Object> get props => [workshops];
}

class DeliveryWorkersLoaded extends RegionalManagerState {
  final List<DeliveryWorker> workers;

  const DeliveryWorkersLoaded(this.workers);

  @override
  List<Object> get props => [workers];
}

class RegionalManagerError extends RegionalManagerState {
  final String message;

  const RegionalManagerError(this.message);

  @override
  List<Object> get props => [message];
}

