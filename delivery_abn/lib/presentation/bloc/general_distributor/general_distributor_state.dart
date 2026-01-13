part of 'general_distributor_bloc.dart';

abstract class GeneralDistributorState extends Equatable {
  const GeneralDistributorState();

  @override
  List<Object?> get props => [];
}

class GeneralDistributorInitial extends GeneralDistributorState {}

class GeneralDistributorLoading extends GeneralDistributorState {}

class DashboardLoaded extends GeneralDistributorState {
  final DashboardStatsModel stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class MaintenanceRequestsLoaded extends GeneralDistributorState {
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

class UnassignedRequestsLoaded extends GeneralDistributorState {
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const UnassignedRequestsLoaded({
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [requests, hasMore, currentPage];
}

class DoneRequestsLoaded extends GeneralDistributorState {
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

class DashboardWithUnassignedRequestsLoaded extends GeneralDistributorState {
  final DashboardStatsModel stats;
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const DashboardWithUnassignedRequestsLoaded({
    required this.stats,
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [stats, requests, hasMore, currentPage];
}

class DashboardWithDoneRequestsLoaded extends GeneralDistributorState {
  final DashboardStatsModel stats;
  final List<MaintenanceRequest> requests;
  final bool hasMore;
  final int currentPage;

  const DashboardWithDoneRequestsLoaded({
    required this.stats,
    required this.requests,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [stats, requests, hasMore, currentPage];
}

class DashboardWithAllDataLoaded extends GeneralDistributorState {
  final DashboardStatsModel stats;
  final List<MaintenanceRequest> unassignedRequests;
  final List<MaintenanceRequest> doneRequests;
  final List<Order> deliveryOrders;
  final bool hasMoreUnassigned;
  final bool hasMoreDone;
  final bool hasMoreDeliveryOrders;
  final int currentPageUnassigned;
  final int currentPageDone;
  final int currentPageDeliveryOrders;

  const DashboardWithAllDataLoaded({
    required this.stats,
    required this.unassignedRequests,
    required this.doneRequests,
    this.deliveryOrders = const [],
    required this.hasMoreUnassigned,
    required this.hasMoreDone,
    this.hasMoreDeliveryOrders = false,
    required this.currentPageUnassigned,
    required this.currentPageDone,
    this.currentPageDeliveryOrders = 1,
  });

  @override
  List<Object> get props => [
        stats,
        unassignedRequests,
        doneRequests,
        deliveryOrders,
        hasMoreUnassigned,
        hasMoreDone,
        hasMoreDeliveryOrders,
        currentPageUnassigned,
        currentPageDone,
        currentPageDeliveryOrders,
      ];
}

class MaintenanceRequestDetailLoaded extends GeneralDistributorState {
  final MaintenanceRequest request;

  const MaintenanceRequestDetailLoaded(this.request);

  @override
  List<Object> get props => [request];
}

class CityAssigned extends GeneralDistributorState {
  final MaintenanceRequest request;

  const CityAssigned(this.request);

  @override
  List<Object> get props => [request];
}

class DeliveryCreated extends GeneralDistributorState {
  final Order order;

  const DeliveryCreated(this.order);

  @override
  List<Object> get props => [order];
}

class RegionalManagersLoaded extends GeneralDistributorState {
  final List<RegionalManager> managers;

  const RegionalManagersLoaded(this.managers);

  @override
  List<Object> get props => [managers];
}

class CitiesLoaded extends GeneralDistributorState {
  final List<City> cities;

  const CitiesLoaded(this.cities);

  @override
  List<Object> get props => [cities];
}

class DeliveryOrdersLoaded extends GeneralDistributorState {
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

class OrderAssignedToCity extends GeneralDistributorState {
  final Order order;

  const OrderAssignedToCity(this.order);

  @override
  List<Object> get props => [order];
}

class GeneralDistributorError extends GeneralDistributorState {
  final String message;

  const GeneralDistributorError(this.message);

  @override
  List<Object> get props => [message];
}
