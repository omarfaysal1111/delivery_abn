part of 'admin_manager_bloc.dart';

abstract class AdminManagerState extends Equatable {
  const AdminManagerState();

  @override
  List<Object?> get props => [];
}

class AdminManagerInitial extends AdminManagerState {}

class AdminManagerLoading extends AdminManagerState {}

class DashboardLoaded extends AdminManagerState {
  final DashboardStats stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class MaintenanceRequestsLoaded extends AdminManagerState {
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

class MaintenanceRequestDetailLoaded extends AdminManagerState {
  final MaintenanceRequest request;

  const MaintenanceRequestDetailLoaded(this.request);

  @override
  List<Object> get props => [request];
}

class CityAssigned extends AdminManagerState {
  final MaintenanceRequest request;

  const CityAssigned(this.request);

  @override
  List<Object> get props => [request];
}

class DeliveryOrdersLoaded extends AdminManagerState {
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

class UsersLoaded extends AdminManagerState {
  final List<User> users;
  final bool hasMore;
  final int currentPage;

  const UsersLoaded({
    required this.users,
    required this.hasMore,
    required this.currentPage,
  });

  @override
  List<Object> get props => [users, hasMore, currentPage];
}

class CitiesLoaded extends AdminManagerState {
  final List<City> cities;

  const CitiesLoaded(this.cities);

  @override
  List<Object> get props => [cities];
}

class WorkshopsLoaded extends AdminManagerState {
  final List<Workshop> workshops;

  const WorkshopsLoaded(this.workshops);

  @override
  List<Object> get props => [workshops];
}

class AdminManagerError extends AdminManagerState {
  final String message;

  const AdminManagerError(this.message);

  @override
  List<Object> get props => [message];
}

