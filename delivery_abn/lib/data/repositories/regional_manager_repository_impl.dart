import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/maintenance_request.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/workshop.dart';
import '../../domain/entities/delivery_worker.dart';
import '../../domain/entities/paginated_response.dart';
import '../../domain/repositories/regional_manager_repository.dart';
import '../datasources/regional_manager_remote_datasource.dart';

class RegionalManagerRepositoryImpl implements RegionalManagerRepository {
  final RegionalManagerRemoteDataSource remoteDataSource;

  RegionalManagerRepositoryImpl({required this.remoteDataSource});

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
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getAssignedRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getAssignedRequests(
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
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getDoneRequests(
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
  Future<Result<MaintenanceRequest>> assignToWorkshop(String requestId, String workshopId) async {
    try {
      final request = await remoteDataSource.assignToWorkshop(requestId, workshopId);
      return Success(request);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Order>> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    try {
      final order = await remoteDataSource.createDelivery(
        requestId: requestId,
        deliveryWorkerId: deliveryWorkerId,
        deliveryDate: deliveryDate,
        deliveryTime: deliveryTime,
      );
      return Success(order);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PaginatedResponse<Order>>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getDeliveryOrders(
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
  Future<Result<Order>> assignToWorker(
    String orderId,
    String deliveryId,
    String workerId,
    String deliveryDate,
    String deliveryTime,
  ) async {
    try {
      final order = await remoteDataSource.assignToWorker(
        orderId,
        deliveryId,
        workerId,
        deliveryDate: deliveryDate,
        deliveryTime: deliveryTime,
      );
      return Success(order);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Workshop>>> getWorkshops() async {
    try {
      final workshops = await remoteDataSource.getWorkshops();
      return Success(workshops);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DeliveryWorker>>> getDeliveryWorkers() async {
    try {
      final workers = await remoteDataSource.getDeliveryWorkers();
      return Success(workers);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DeliveryWorker>>> getWorkers() async {
    try {
      final workers = await remoteDataSource.getWorkers();
      return Success(workers);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getWorkerLocation(String workerId) async {
    try {
      final location = await remoteDataSource.getWorkerLocation(workerId);
      return Success(location);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Order>>> getWorkerAssignments(String workerId) async {
    try {
      final orders = await remoteDataSource.getWorkerAssignments(workerId);
      return Success(orders);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}

