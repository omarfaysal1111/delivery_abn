import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/comment.dart';
import '../../../domain/usecases/workshop_manager/get_dashboard_stats_usecase.dart';
import '../../../domain/usecases/workshop_manager/get_maintenance_requests_usecase.dart';
import '../../../domain/usecases/workshop_manager/get_maintenance_request_detail_usecase.dart';
import '../../../domain/usecases/workshop_manager/update_status_usecase.dart';
import '../../../domain/usecases/workshop_manager/mark_done_usecase.dart';
import '../../../domain/usecases/workshop_manager/get_comments_usecase.dart';
import '../../../domain/usecases/workshop_manager/add_comment_usecase.dart';

part 'workshop_manager_event.dart';
part 'workshop_manager_state.dart';

class WorkshopManagerBloc extends Bloc<WorkshopManagerEvent, WorkshopManagerState> {
  final GetDashboardStatsUseCase getDashboardStatsUseCase;
  final GetMaintenanceRequestsUseCase getMaintenanceRequestsUseCase;
  final GetMaintenanceRequestDetailUseCase getMaintenanceRequestDetailUseCase;
  final UpdateStatusUseCase updateStatusUseCase;
  final MarkDoneUseCase markDoneUseCase;
  final GetCommentsUseCase getCommentsUseCase;
  final AddCommentUseCase addCommentUseCase;

  WorkshopManagerBloc({
    required this.getDashboardStatsUseCase,
    required this.getMaintenanceRequestsUseCase,
    required this.getMaintenanceRequestDetailUseCase,
    required this.updateStatusUseCase,
    required this.markDoneUseCase,
    required this.getCommentsUseCase,
    required this.addCommentUseCase,
  }) : super(WorkshopManagerInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<LoadMaintenanceRequestsEvent>(_onLoadMaintenanceRequests);
    on<LoadMaintenanceRequestDetailEvent>(_onLoadMaintenanceRequestDetail);
    on<UpdateStatusEvent>(_onUpdateStatus);
    on<MarkDoneEvent>(_onMarkDone);
    on<LoadCommentsEvent>(_onLoadComments);
    on<AddCommentEvent>(_onAddComment);
    on<ResetBlocEvent>(_onResetBloc);
  }

  Future<void> _onResetBloc(
    ResetBlocEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerInitial());
  }

  /// Public method to reset the bloc to initial state
  void reset() {
    add(const ResetBlocEvent());
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await getDashboardStatsUseCase();
    result.when(
      success: (stats) => emit(DashboardLoaded(stats)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequests(
    LoadMaintenanceRequestsEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    // Only emit loading if it's the first page or refresh
    if (event.page == 1) {
      emit(WorkshopManagerLoading());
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
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onLoadMaintenanceRequestDetail(
    LoadMaintenanceRequestDetailEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await getMaintenanceRequestDetailUseCase(event.requestId);
    result.when(
      success: (request) => emit(MaintenanceRequestDetailLoaded(request)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onUpdateStatus(
    UpdateStatusEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await updateStatusUseCase(event.requestId, event.status);
    result.when(
      success: (request) => emit(StatusUpdated(request)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onMarkDone(
    MarkDoneEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await markDoneUseCase(event.requestId);
    result.when(
      success: (request) => emit(RequestMarkedDone(request)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onLoadComments(
    LoadCommentsEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await getCommentsUseCase(event.requestId);
    result.when(
      success: (comments) => emit(CommentsLoaded(comments)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }

  Future<void> _onAddComment(
    AddCommentEvent event,
    Emitter<WorkshopManagerState> emit,
  ) async {
    emit(WorkshopManagerLoading());
    final result = await addCommentUseCase(event.requestId, event.comment);
    result.when(
      success: (comment) => emit(CommentAdded(comment)),
      error: (failure) => emit(WorkshopManagerError(failure.message)),
    );
  }
}

