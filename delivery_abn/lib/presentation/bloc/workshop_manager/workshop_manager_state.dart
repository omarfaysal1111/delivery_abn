part of 'workshop_manager_bloc.dart';

abstract class WorkshopManagerState extends Equatable {
  const WorkshopManagerState();

  @override
  List<Object?> get props => [];
}

class WorkshopManagerInitial extends WorkshopManagerState {}

class WorkshopManagerLoading extends WorkshopManagerState {}

class DashboardLoaded extends WorkshopManagerState {
  final DashboardStats stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class MaintenanceRequestsLoaded extends WorkshopManagerState {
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

class MaintenanceRequestDetailLoaded extends WorkshopManagerState {
  final MaintenanceRequest request;

  const MaintenanceRequestDetailLoaded(this.request);

  @override
  List<Object> get props => [request];
}

class StatusUpdated extends WorkshopManagerState {
  final MaintenanceRequest request;

  const StatusUpdated(this.request);

  @override
  List<Object> get props => [request];
}

class RequestMarkedDone extends WorkshopManagerState {
  final MaintenanceRequest request;

  const RequestMarkedDone(this.request);

  @override
  List<Object> get props => [request];
}

class CommentsLoaded extends WorkshopManagerState {
  final List<Comment> comments;

  const CommentsLoaded(this.comments);

  @override
  List<Object> get props => [comments];
}

class CommentAdded extends WorkshopManagerState {
  final Comment comment;

  const CommentAdded(this.comment);

  @override
  List<Object> get props => [comment];
}

class WorkshopManagerError extends WorkshopManagerState {
  final String message;

  const WorkshopManagerError(this.message);

  @override
  List<Object> get props => [message];
}

