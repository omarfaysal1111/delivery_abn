import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/maintenance_request.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/paginated_response.dart';
import '../../domain/repositories/workshop_manager_repository.dart';
import '../datasources/workshop_manager_remote_datasource.dart';

class WorkshopManagerRepositoryImpl implements WorkshopManagerRepository {
  final WorkshopManagerRemoteDataSource remoteDataSource;

  WorkshopManagerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<DashboardStats>> getDashboard() async {
    try {
      final stats = await remoteDataSource.getDashboard();
      return Success(stats);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getMaintenanceRequests(
        status: status,
        page: page,
        perPage: perPage,
      );
      return Success(response);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(String id) async {
    try {
      final request = await remoteDataSource.getMaintenanceRequestDetail(id);
      return Success(request);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MaintenanceRequest>> updateStatus(String requestId, String status) async {
    try {
      final request = await remoteDataSource.updateStatus(requestId, status);
      return Success(request);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MaintenanceRequest>> markDone(String requestId) async {
    try {
      final request = await remoteDataSource.markDone(requestId);
      return Success(request);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Comment>>> getComments(String requestId) async {
    try {
      final comments = await remoteDataSource.getComments(requestId);
      return Success(comments);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Comment>> addComment(String requestId, String comment) async {
    try {
      final commentModel = await remoteDataSource.addComment(requestId, comment);
      return Success(commentModel);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}

