import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/workshop.dart';
import '../../../domain/entities/delivery_worker.dart';
import '../../../domain/usecases/regional_manager/get_dashboard_stats_usecase.dart';
import '../../../domain/usecases/regional_manager/get_maintenance_requests_usecase.dart';
import '../../../domain/usecases/regional_manager/get_assigned_requests_usecase.dart';
import '../../../domain/usecases/regional_manager/get_done_requests_usecase.dart';
import '../../../domain/usecases/regional_manager/get_maintenance_request_detail_usecase.dart';
import '../../../domain/usecases/regional_manager/assign_to_workshop_usecase.dart';
import '../../../domain/usecases/regional_manager/create_delivery_usecase.dart';
import '../../../domain/usecases/regional_manager/get_delivery_orders_usecase.dart';
import '../../../domain/usecases/regional_manager/assign_to_worker_usecase.dart';
import '../../../domain/usecases/regional_manager/get_workshops_usecase.dart';
import '../../../domain/usecases/regional_manager/get_delivery_workers_usecase.dart';

part 'regional_manager_event.dart';
part 'regional_manager_state.dart';

class RegionalManagerBloc
    extends Bloc<RegionalManagerEvent, RegionalManagerState> {
  final GetDashboardStatsUseCase getDashboardStatsUseCase;
  final GetMaintenanceRequestsUseCase getMaintenanceRequestsUseCase;
  final GetAssignedRequestsUseCase getAssignedRequestsUseCase;
  final GetDoneRequestsUseCase getDoneRequestsUseCase;
  final GetMaintenanceRequestDetailUseCase getMaintenanceRequestDetailUseCase;
  final AssignToWorkshopUseCase assignToWorkshopUseCase;
  final CreateDeliveryUseCase createDeliveryUseCase;
  final GetDeliveryOrdersUseCase getDeliveryOrdersUseCase;
  final AssignToWorkerUseCase assignToWorkerUseCase;
  final GetWorkshopsUseCase getWorkshopsUseCase;
  final GetDeliveryWorkersUseCase getDeliveryWorkersUseCase;

  RegionalManagerBloc({
    required this.getDashboardStatsUseCase,
    required this.getMaintenanceRequestsUseCase,
    required this.getAssignedRequestsUseCase,
    required this.getDoneRequestsUseCase,
    required this.getMaintenanceRequestDetailUseCase,
    required this.assignToWorkshopUseCase,
    required this.createDeliveryUseCase,
    required this.getDeliveryOrdersUseCase,
    required this.assignToWorkerUseCase,
    required this.getWorkshopsUseCase,
    required this.getDeliveryWorkersUseCase,
  }) : super(RegionalManagerInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<LoadMaintenanceRequestsEvent>(_onLoadMaintenanceRequests);
    on<LoadAssignedRequestsEvent>(_onLoadAssignedRequests);
    on<LoadDoneRequestsEvent>(_onLoadDoneRequests);
    on<LoadMaintenanceRequestDetailEvent>(_onLoadMaintenanceRequestDetail);
    on<AssignToWorkshopEvent>(_onAssignToWorkshop);
    on<CreateDeliveryEvent>(_onCreateDelivery);
    on<LoadDeliveryOrdersEvent>(_onLoadDeliveryOrders);
    on<AssignToWorkerEvent>(_onAssignToWorker);
    on<LoadWorkshopsEvent>(_onLoadWorkshops);
    on<LoadDeliveryWorkersEvent>(_onLoadDeliveryWorkers);
    on<ResetBlocEvent>(_onResetBloc);
  }

  Future<void> _onResetBloc(
    ResetBlocEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerInitial());
  }

  /// Public method to reset the bloc to initial state
  void reset() {
    add(const ResetBlocEvent());
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await getDashboardStatsUseCase();
    result.when(
      success: (stats) => emit(DashboardLoaded(stats)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequests(
    LoadMaintenanceRequestsEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(RegionalManagerLoading());
    }

    final result = await getMaintenanceRequestsUseCase(
      status: event.status,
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
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadAssignedRequests(
    LoadAssignedRequestsEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(RegionalManagerLoading());
    }

    final result = await getAssignedRequestsUseCase(
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (event.page == 1) {
          // First page or refresh - replace the list
          emit(
            AssignedRequestsLoaded(
              requests: paginatedResponse.data,
              hasMore: paginatedResponse.pagination.hasMore,
              currentPage: paginatedResponse.pagination.currentPage,
            ),
          );
        } else {
          // Subsequent pages - append to existing list
          final previousState = state;
          if (previousState is AssignedRequestsLoaded) {
            emit(
              AssignedRequestsLoaded(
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
              AssignedRequestsLoaded(
                requests: paginatedResponse.data,
                hasMore: paginatedResponse.pagination.hasMore,
                currentPage: paginatedResponse.pagination.currentPage,
              ),
            );
          }
        }
      },
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadDoneRequests(
    LoadDoneRequestsEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(RegionalManagerLoading());
    }

    final result = await getDoneRequestsUseCase(
      page: event.page,
      perPage: event.perPage,
    );

    result.when(
      success: (paginatedResponse) {
        if (event.page == 1) {
          // First page or refresh - replace the list
          emit(
            DoneRequestsLoaded(
              requests: paginatedResponse.data,
              hasMore: paginatedResponse.pagination.hasMore,
              currentPage: paginatedResponse.pagination.currentPage,
            ),
          );
        } else {
          // Subsequent pages - append to existing list
          final previousState = state;
          if (previousState is DoneRequestsLoaded) {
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
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequestDetail(
    LoadMaintenanceRequestDetailEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await getMaintenanceRequestDetailUseCase(event.requestId);
    result.when(
      success: (request) => emit(MaintenanceRequestDetailLoaded(request)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onAssignToWorkshop(
    AssignToWorkshopEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await assignToWorkshopUseCase(
      event.requestId,
      event.workshopId,
    );
    result.when(
      success: (request) => emit(WorkshopAssigned(request)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onCreateDelivery(
    CreateDeliveryEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await createDeliveryUseCase(
      requestId: event.requestId,
      deliveryWorkerId: event.deliveryWorkerId,
      deliveryDate: event.deliveryDate,
      deliveryTime: event.deliveryTime,
    );
    result.when(
      success: (order) => emit(DeliveryCreated(order)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadDeliveryOrders(
    LoadDeliveryOrdersEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(RegionalManagerLoading());
    }

    final result = await getDeliveryOrdersUseCase(
      status: event.status,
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
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onAssignToWorker(
    AssignToWorkerEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await assignToWorkerUseCase(
      event.orderId,
      event.deliveryId,
      event.workerId,
      event.deliveryDate,
      event.deliveryTime,
    );
    result.when(
      success: (order) => emit(WorkerAssigned(order)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadWorkshops(
    LoadWorkshopsEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await getWorkshopsUseCase();
    result.when(
      success: (workshops) => emit(WorkshopsLoaded(workshops)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }

  Future<void> _onLoadDeliveryWorkers(
    LoadDeliveryWorkersEvent event,
    Emitter<RegionalManagerState> emit,
  ) async {
    emit(RegionalManagerLoading());
    final result = await getDeliveryWorkersUseCase();
    result.when(
      success: (workers) => emit(DeliveryWorkersLoaded(workers)),
      error: (failure) => emit(RegionalManagerError(failure.message)),
    );
  }
}
