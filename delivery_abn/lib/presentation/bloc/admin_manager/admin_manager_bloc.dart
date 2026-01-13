import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/city.dart';
import '../../../domain/entities/workshop.dart';
import '../../../domain/usecases/admin_manager/get_dashboard_stats_usecase.dart';
import '../../../domain/usecases/admin_manager/get_maintenance_requests_usecase.dart';
import '../../../domain/usecases/admin_manager/get_maintenance_request_detail_usecase.dart';
import '../../../domain/usecases/admin_manager/assign_to_city_usecase.dart';
import '../../../domain/usecases/admin_manager/get_delivery_orders_usecase.dart';
import '../../../domain/usecases/admin_manager/get_users_usecase.dart';
import '../../../domain/usecases/admin_manager/get_cities_usecase.dart';
import '../../../domain/usecases/admin_manager/get_workshops_usecase.dart';

part 'admin_manager_event.dart';
part 'admin_manager_state.dart';

class AdminManagerBloc extends Bloc<AdminManagerEvent, AdminManagerState> {
  final GetDashboardStatsUseCase getDashboardStatsUseCase;
  final GetMaintenanceRequestsUseCase getMaintenanceRequestsUseCase;
  final GetMaintenanceRequestDetailUseCase getMaintenanceRequestDetailUseCase;
  final AssignToCityUseCase assignToCityUseCase;
  final GetDeliveryOrdersUseCase getDeliveryOrdersUseCase;
  final GetUsersUseCase getUsersUseCase;
  final GetCitiesUseCase getCitiesUseCase;
  final GetWorkshopsUseCase getWorkshopsUseCase;

  AdminManagerBloc({
    required this.getDashboardStatsUseCase,
    required this.getMaintenanceRequestsUseCase,
    required this.getMaintenanceRequestDetailUseCase,
    required this.assignToCityUseCase,
    required this.getDeliveryOrdersUseCase,
    required this.getUsersUseCase,
    required this.getCitiesUseCase,
    required this.getWorkshopsUseCase,
  }) : super(AdminManagerInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<LoadMaintenanceRequestsEvent>(_onLoadMaintenanceRequests);
    on<LoadMaintenanceRequestDetailEvent>(_onLoadMaintenanceRequestDetail);
    on<AssignToCityEvent>(_onAssignToCity);
    on<LoadDeliveryOrdersEvent>(_onLoadDeliveryOrders);
    on<LoadUsersEvent>(_onLoadUsers);
    on<LoadCitiesEvent>(_onLoadCities);
    on<LoadWorkshopsEvent>(_onLoadWorkshops);
    on<ResetBlocEvent>(_onResetBloc);
  }

  Future<void> _onResetBloc(
    ResetBlocEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerInitial());
  }

  /// Public method to reset the bloc to initial state
  void reset() {
    add(const ResetBlocEvent());
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerLoading());

    final result = await getDashboardStatsUseCase();

    result.when(
      success: (stats) => emit(DashboardLoaded(stats)),
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequests(
    LoadMaintenanceRequestsEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(AdminManagerLoading());
    }

    final result = await getMaintenanceRequestsUseCase(
      status: event.status,
      region: event.region,
      workshop: event.workshop,
      unassigned: event.unassigned,
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (event.page == 1) {
          // First page or refresh - replace the list
          emit(
            MaintenanceRequestsLoaded(
              requests: paginatedResponse.data,
              hasMore: paginatedResponse.pagination.hasMore,
              currentPage: paginatedResponse.pagination.currentPage,
            ),
          );
        } else {
          // Subsequent pages - append to existing list
          final previousState = state;
          if (previousState is MaintenanceRequestsLoaded) {
            emit(
              MaintenanceRequestsLoaded(
                requests: [
                  ...previousState.requests,
                  ...paginatedResponse.data,
                ],
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else {
            emit(
              MaintenanceRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequestDetail(
    LoadMaintenanceRequestDetailEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerLoading());

    final result = await getMaintenanceRequestDetailUseCase(event.requestId);

    result.when(
      success: (request) => emit(MaintenanceRequestDetailLoaded(request)),
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onAssignToCity(
    AssignToCityEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerLoading());

    final result = await assignToCityUseCase(event.requestId, event.cityId);

    result.when(
      success: (request) => emit(CityAssigned(request)),
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadDeliveryOrders(
    LoadDeliveryOrdersEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(AdminManagerLoading());
    }

    final result = await getDeliveryOrdersUseCase(
      status: event.status,
      deliveryStatus: event.deliveryStatus,
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (event.page == 1) {
          // First page or refresh - replace the list
          emit(
            DeliveryOrdersLoaded(
              orders: paginatedResponse.data,
              hasMore: paginatedResponse.pagination.hasMore,
              currentPage: paginatedResponse.pagination.currentPage,
            ),
          );
        } else {
          // Subsequent pages - append to existing list
          final previousState = state;
          if (previousState is DeliveryOrdersLoaded) {
            emit(
              DeliveryOrdersLoaded(
                orders: [...previousState.orders, ...paginatedResponse.data],
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else {
            emit(
              DeliveryOrdersLoaded(
                orders: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadUsers(
    LoadUsersEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(AdminManagerLoading());
    }

    final result = await getUsersUseCase(
      role: event.role,
      isActive: event.isActive,
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (event.page == 1) {
          // First page or refresh - replace the list
          emit(
            UsersLoaded(
              users: paginatedResponse.data,
              hasMore: paginatedResponse.pagination.hasMore,
              currentPage: paginatedResponse.pagination.currentPage,
            ),
          );
        } else {
          // Subsequent pages - append to existing list
          final previousState = state;
          if (previousState is UsersLoaded) {
            emit(
              UsersLoaded(
                users: [...previousState.users, ...paginatedResponse.data],
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else {
            emit(
              UsersLoaded(
                users: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadCities(
    LoadCitiesEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerLoading());

    final result = await getCitiesUseCase();

    result.when(
      success: (cities) => emit(CitiesLoaded(cities)),
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }

  Future<void> _onLoadWorkshops(
    LoadWorkshopsEvent event,
    Emitter<AdminManagerState> emit,
  ) async {
    emit(AdminManagerLoading());

    final result = await getWorkshopsUseCase();

    result.when(
      success: (workshops) => emit(WorkshopsLoaded(workshops)),
      error: (failure) => emit(AdminManagerError(failure.message)),
    );
  }
}
