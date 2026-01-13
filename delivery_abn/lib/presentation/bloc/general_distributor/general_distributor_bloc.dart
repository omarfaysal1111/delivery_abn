import 'package:delivery_abn/data/models/dashboard_stats_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/regional_manager.dart';
import '../../../domain/entities/city.dart';
import '../../../domain/entities/paginated_response.dart';
import '../../../domain/usecases/general_distributor/get_dashboard_stats_usecase.dart';
import '../../../domain/usecases/general_distributor/get_maintenance_requests_usecase.dart';
import '../../../domain/usecases/general_distributor/get_unassigned_requests_usecase.dart';
import '../../../domain/usecases/general_distributor/get_done_requests_usecase.dart';
import '../../../domain/usecases/general_distributor/create_delivery_usecase.dart';
import '../../../domain/usecases/general_distributor/get_regional_managers_usecase.dart';
import '../../../domain/usecases/general_distributor/get_delivery_orders_usecase.dart';
import '../../../domain/usecases/general_distributor/assign_order_to_city_usecase.dart';
import '../../../domain/usecases/admin_manager/get_maintenance_request_detail_usecase.dart';
import '../../../domain/usecases/admin_manager/assign_to_city_usecase.dart';
import '../../../domain/usecases/admin_manager/get_cities_usecase.dart';

part 'general_distributor_event.dart';
part 'general_distributor_state.dart';

class GeneralDistributorBloc
    extends Bloc<GeneralDistributorEvent, GeneralDistributorState> {
  final GetDashboardStatsUseCase getDashboardStatsUseCase;
  final GetMaintenanceRequestsUseCase getMaintenanceRequestsUseCase;
  final GetUnassignedRequestsUseCase getUnassignedRequestsUseCase;
  final GetDoneRequestsUseCase getDoneRequestsUseCase;
  final GetMaintenanceRequestDetailUseCase getMaintenanceRequestDetailUseCase;
  final AssignToCityUseCase assignToCityUseCase;
  final CreateDeliveryUseCase createDeliveryUseCase;
  final GetRegionalManagersUseCase getRegionalManagersUseCase;
  final GetCitiesUseCase getCitiesUseCase;
  final GetDeliveryOrdersUseCase getDeliveryOrdersUseCase;
  final AssignOrderToCityUseCase assignOrderToCityUseCase;

  GeneralDistributorBloc({
    required this.getDashboardStatsUseCase,
    required this.getMaintenanceRequestsUseCase,
    required this.getUnassignedRequestsUseCase,
    required this.getDoneRequestsUseCase,
    required this.getMaintenanceRequestDetailUseCase,
    required this.assignToCityUseCase,
    required this.createDeliveryUseCase,
    required this.getRegionalManagersUseCase,
    required this.getCitiesUseCase,
    required this.getDeliveryOrdersUseCase,
    required this.assignOrderToCityUseCase,
  }) : super(GeneralDistributorInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<LoadMaintenanceRequestsEvent>(_onLoadMaintenanceRequests);
    on<LoadUnassignedRequestsEvent>(_onLoadUnassignedRequests);
    on<LoadDoneRequestsEvent>(_onLoadDoneRequests);
    on<LoadMaintenanceRequestDetailEvent>(_onLoadMaintenanceRequestDetail);
    on<AssignToCityEvent>(_onAssignToCity);
    on<CreateDeliveryEvent>(_onCreateDelivery);
    on<LoadRegionalManagersEvent>(_onLoadRegionalManagers);
    on<LoadCitiesEvent>(_onLoadCities);
    on<LoadDeliveryOrdersEvent>(_onLoadDeliveryOrders);
    on<AssignOrderToCityEvent>(_onAssignOrderToCity);
    on<ResetBlocEvent>(_onResetBloc);
  }

  Future<void> _onResetBloc(
    ResetBlocEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorInitial());
  }

  /// Public method to reset the bloc to initial state
  void reset() {
    add(const ResetBlocEvent());
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await getDashboardStatsUseCase();
    result.when(
      success: (stats) => emit(DashboardLoaded(stats)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequests(
    LoadMaintenanceRequestsEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(GeneralDistributorLoading());
    }

    final result = await getMaintenanceRequestsUseCase(
      status: event.status,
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
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onLoadUnassignedRequests(
    LoadUnassignedRequestsEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    // Don't emit loading state for secondary data to preserve dashboard state
    final result = await getUnassignedRequestsUseCase(
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        // Preserve previous state (like DashboardLoaded) and add unassigned requests
        final previousState = state;
        DashboardStatsModel? dashboardStats;
        List<MaintenanceRequest> doneRequests = [];
        List<Order> deliveryOrders = [];
        bool hasMoreDone = false;
        bool hasMoreDeliveryOrders = false;
        int currentPageDone = 1;
        int currentPageDeliveryOrders = 1;
        
        if (previousState is DashboardLoaded) {
          dashboardStats = previousState.stats;
        } else if (previousState is DashboardWithAllDataLoaded) {
          dashboardStats = previousState.stats;
          doneRequests = previousState.doneRequests;
          deliveryOrders = previousState.deliveryOrders;
          hasMoreDone = previousState.hasMoreDone;
          hasMoreDeliveryOrders = previousState.hasMoreDeliveryOrders;
          currentPageDone = previousState.currentPageDone;
          currentPageDeliveryOrders = previousState.currentPageDeliveryOrders;
        }
        
        if (event.page == 1) {
          // First page or refresh - replace the list
          if (dashboardStats != null) {
            if (doneRequests.isNotEmpty || deliveryOrders.isNotEmpty) {
              // We have all data - emit DashboardWithAllDataLoaded
              emit(
                DashboardWithAllDataLoaded(
                  stats: dashboardStats,
                  unassignedRequests: paginatedResponse.data,
                  doneRequests: doneRequests,
                  deliveryOrders: deliveryOrders,
                  hasMoreUnassigned: paginatedResponse.pagination.hasMore,
                  hasMoreDone: hasMoreDone,
                  hasMoreDeliveryOrders: hasMoreDeliveryOrders,
                  currentPageUnassigned: paginatedResponse.pagination.currentPage,
                  currentPageDone: currentPageDone,
                  currentPageDeliveryOrders: currentPageDeliveryOrders,
                ),
              );
            } else {
              // Emit combined state with dashboard stats
              emit(
                DashboardWithUnassignedRequestsLoaded(
                  stats: dashboardStats,
                  requests: paginatedResponse.data,
                  hasMore: paginatedResponse.pagination.hasMore,
                  currentPage: paginatedResponse.pagination.currentPage,
                ),
              );
            }
          } else {
            emit(
              UnassignedRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        } else {
          // Subsequent pages - append to existing list
          if (previousState is DashboardWithUnassignedRequestsLoaded) {
            emit(
              DashboardWithUnassignedRequestsLoaded(
                stats: previousState.stats,
                requests: [
                  ...previousState.requests,
                  ...paginatedResponse.data,
                ],
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else if (previousState is UnassignedRequestsLoaded) {
            emit(
              UnassignedRequestsLoaded(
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
              UnassignedRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) {
        // Don't emit error for secondary data, just log it
        // This prevents losing the dashboard state
      },
    );
  }

  Future<void> _onLoadDoneRequests(
    LoadDoneRequestsEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    // Don't emit loading state for secondary data to preserve dashboard state
    final result = await getDoneRequestsUseCase(
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        // Preserve previous state (like DashboardLoaded) and add done requests
        final previousState = state;
        DashboardStatsModel? dashboardStats;
        List<MaintenanceRequest> unassignedRequests = [];
        List<Order> deliveryOrders = [];
        bool hasMoreUnassigned = false;
        bool hasMoreDeliveryOrders = false;
        int currentPageUnassigned = 1;
        int currentPageDeliveryOrders = 1;
        
        if (previousState is DashboardLoaded) {
          dashboardStats = previousState.stats;
        } else if (previousState is DashboardWithUnassignedRequestsLoaded) {
          dashboardStats = previousState.stats;
          unassignedRequests = previousState.requests;
          hasMoreUnassigned = previousState.hasMore;
          currentPageUnassigned = previousState.currentPage;
        } else if (previousState is DashboardWithAllDataLoaded) {
          dashboardStats = previousState.stats;
          unassignedRequests = previousState.unassignedRequests;
          deliveryOrders = previousState.deliveryOrders;
          hasMoreUnassigned = previousState.hasMoreUnassigned;
          hasMoreDeliveryOrders = previousState.hasMoreDeliveryOrders;
          currentPageUnassigned = previousState.currentPageUnassigned;
          currentPageDeliveryOrders = previousState.currentPageDeliveryOrders;
        }
        
        if (event.page == 1) {
          // First page or refresh - replace the list
          if (dashboardStats != null && (unassignedRequests.isNotEmpty || deliveryOrders.isNotEmpty)) {
            // Emit combined state with dashboard stats, unassigned requests, and/or delivery orders
            emit(
              DashboardWithAllDataLoaded(
                stats: dashboardStats,
                unassignedRequests: unassignedRequests,
                doneRequests: paginatedResponse.data,
                deliveryOrders: deliveryOrders,
                hasMoreUnassigned: hasMoreUnassigned,
                hasMoreDone: paginatedResponse.pagination.hasMore,
                hasMoreDeliveryOrders: hasMoreDeliveryOrders,
                currentPageUnassigned: currentPageUnassigned,
                currentPageDone: paginatedResponse.pagination.currentPage,
                currentPageDeliveryOrders: currentPageDeliveryOrders,
              ),
            );
          } else if (dashboardStats != null) {
            // Emit combined state with dashboard stats
            emit(
              DashboardWithDoneRequestsLoaded(
                stats: dashboardStats,
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else {
            emit(
              DoneRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        } else {
          // Subsequent pages - append to existing list
          if (previousState is DashboardWithAllDataLoaded) {
            emit(
              DashboardWithAllDataLoaded(
                stats: previousState.stats,
                unassignedRequests: previousState.unassignedRequests,
                doneRequests: [
                  ...previousState.doneRequests,
                  ...paginatedResponse.data,
                ],
                deliveryOrders: previousState.deliveryOrders,
                hasMoreUnassigned: previousState.hasMoreUnassigned,
                hasMoreDone: paginatedResponse.pagination.hasMore,
                hasMoreDeliveryOrders: previousState.hasMoreDeliveryOrders,
                currentPageUnassigned: previousState.currentPageUnassigned,
                currentPageDone: paginatedResponse.pagination.currentPage,
                currentPageDeliveryOrders: previousState.currentPageDeliveryOrders,
              ),
            );
          } else if (previousState is DashboardWithDoneRequestsLoaded) {
            emit(
              DashboardWithDoneRequestsLoaded(
                stats: previousState.stats,
                requests: [
                  ...previousState.requests,
                  ...paginatedResponse.data,
                ],
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          } else if (previousState is DoneRequestsLoaded) {
            emit(
              DoneRequestsLoaded(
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
              DoneRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) {
        // Don't emit error for secondary data, just log it
        // This prevents losing the dashboard state
      },
    );
  }

  Future<void> _onLoadMaintenanceRequestDetail(
    LoadMaintenanceRequestDetailEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await getMaintenanceRequestDetailUseCase(event.requestId);
    result.when(
      success: (request) => emit(MaintenanceRequestDetailLoaded(request)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onAssignToCity(
    AssignToCityEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await assignToCityUseCase(event.requestId, event.cityId);
    result.when(
      success: (request) => emit(CityAssigned(request)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onCreateDelivery(
    CreateDeliveryEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await createDeliveryUseCase(
      requestId: event.requestId,
      deliveryWorkerId: event.deliveryWorkerId,
      deliveryDate: event.deliveryDate,
      deliveryTime: event.deliveryTime,
    );
    result.when(
      success: (order) => emit(DeliveryCreated(order)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onLoadRegionalManagers(
    LoadRegionalManagersEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await getRegionalManagersUseCase();
    result.when(
      success: (managers) => emit(RegionalManagersLoaded(managers)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onLoadCities(
    LoadCitiesEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await getCitiesUseCase();
    result.when(
      success: (cities) => emit(CitiesLoaded(cities)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onLoadDeliveryOrders(
    LoadDeliveryOrdersEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    // Preserve dashboard state if it exists
    final previousState = state;
    DashboardStatsModel? dashboardStats;
    List<MaintenanceRequest> unassignedRequests = [];
    List<MaintenanceRequest> doneRequests = [];
    bool hasMoreUnassigned = false;
    bool hasMoreDone = false;
    int currentPageUnassigned = 1;
    int currentPageDone = 1;

    // Extract dashboard data from previous state
    if (previousState is DashboardLoaded) {
      dashboardStats = previousState.stats;
    } else if (previousState is DashboardWithUnassignedRequestsLoaded) {
      dashboardStats = previousState.stats;
      unassignedRequests = previousState.requests;
      hasMoreUnassigned = previousState.hasMore;
      currentPageUnassigned = previousState.currentPage;
    } else if (previousState is DashboardWithDoneRequestsLoaded) {
      dashboardStats = previousState.stats;
      doneRequests = previousState.requests;
      hasMoreDone = previousState.hasMore;
      currentPageDone = previousState.currentPage;
    } else if (previousState is DashboardWithAllDataLoaded) {
      dashboardStats = previousState.stats;
      unassignedRequests = previousState.unassignedRequests;
      doneRequests = previousState.doneRequests;
      hasMoreUnassigned = previousState.hasMoreUnassigned;
      hasMoreDone = previousState.hasMoreDone;
      currentPageUnassigned = previousState.currentPageUnassigned;
      currentPageDone = previousState.currentPageDone;
    }

    // Only emit loading if we don't have dashboard state (standalone orders page)
    if (event.page == 1 && dashboardStats == null) {
      emit(GeneralDistributorLoading());
    }

    final result = await getDeliveryOrdersUseCase(
      status: event.status,
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (dashboardStats != null) {
          // We have dashboard state - preserve it
          if (event.page == 1) {
            // First page - replace orders
            emit(
              DashboardWithAllDataLoaded(
                stats: dashboardStats,
                unassignedRequests: unassignedRequests,
                doneRequests: doneRequests,
                deliveryOrders: paginatedResponse.data,
                hasMoreUnassigned: hasMoreUnassigned,
                hasMoreDone: hasMoreDone,
                hasMoreDeliveryOrders: paginatedResponse.pagination.hasMore,
                currentPageUnassigned: currentPageUnassigned,
                currentPageDone: currentPageDone,
                currentPageDeliveryOrders: paginatedResponse.pagination.currentPage,
              ),
            );
          } else {
            // Subsequent pages - append to existing orders
            final previousOrders = previousState is DashboardWithAllDataLoaded
                ? previousState.deliveryOrders
                : <Order>[];
            emit(
              DashboardWithAllDataLoaded(
                stats: dashboardStats,
                unassignedRequests: unassignedRequests,
                doneRequests: doneRequests,
                deliveryOrders: [
                  ...previousOrders,
                  ...paginatedResponse.data,
                ],
                hasMoreUnassigned: hasMoreUnassigned,
                hasMoreDone: hasMoreDone,
                hasMoreDeliveryOrders: paginatedResponse.pagination.hasMore,
                currentPageUnassigned: currentPageUnassigned,
                currentPageDone: currentPageDone,
                currentPageDeliveryOrders: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        } else {
          // No dashboard state - emit standalone orders state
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
            if (previousState is DeliveryOrdersLoaded) {
              emit(
                DeliveryOrdersLoaded(
                  orders: [
                    ...previousState.orders,
                    ...paginatedResponse.data,
                  ],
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
        }
      },
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }

  Future<void> _onAssignOrderToCity(
    AssignOrderToCityEvent event,
    Emitter<GeneralDistributorState> emit,
  ) async {
    emit(GeneralDistributorLoading());
    final result = await assignOrderToCityUseCase(event.orderId, event.cityId, event.deliveryType);
    result.when(
      success: (order) => emit(OrderAssignedToCity(order)),
      error: (failure) => emit(GeneralDistributorError(failure.message)),
    );
  }
}
