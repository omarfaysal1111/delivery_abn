part of 'workshop_manager_bloc.dart';

abstract class WorkshopManagerEvent extends Equatable {
  const WorkshopManagerEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends WorkshopManagerEvent {
  const LoadDashboardEvent();
}

class LoadMaintenanceRequestsEvent extends WorkshopManagerEvent {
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

class LoadMaintenanceRequestDetailEvent extends WorkshopManagerEvent {
  final String requestId;

  const LoadMaintenanceRequestDetailEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class UpdateStatusEvent extends WorkshopManagerEvent {
  final String requestId;
  final String status;

  const UpdateStatusEvent({
    required this.requestId,
    required this.status,
  });

  @override
  List<Object> get props => [requestId, status];
}

class MarkDoneEvent extends WorkshopManagerEvent {
  final String requestId;

  const MarkDoneEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class LoadCommentsEvent extends WorkshopManagerEvent {
  final String requestId;

  const LoadCommentsEvent(this.requestId);

  @override
  List<Object> get props => [requestId];
}

class AddCommentEvent extends WorkshopManagerEvent {
  final String requestId;
  final String comment;

  const AddCommentEvent({
    required this.requestId,
    required this.comment,
  });

  @override
  List<Object> get props => [requestId, comment];
}

class ResetBlocEvent extends WorkshopManagerEvent {
  const ResetBlocEvent();
}






