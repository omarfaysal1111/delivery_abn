import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/maintenance_request.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/workshop.dart';
import '../../domain/entities/paginated_response.dart';
import '../../domain/repositories/admin_manager_repository.dart';
import '../datasources/admin_manager_remote_datasource.dart';

class AdminManagerRepositoryImpl implements AdminManagerRepository {
  final AdminManagerRemoteDataSource remoteDataSource;

  AdminManagerRepositoryImpl({required this.remoteDataSource});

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
    String? region,
    String? workshop,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getMaintenanceRequests(
        status: status,
        region: region,
        workshop: workshop,
        unassigned: unassigned,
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
  Future<Result<MaintenanceRequest>> assignToCity(String requestId, String cityId) async {
    try {
      final request = await remoteDataSource.assignToCity(requestId, cityId);
      return Success(request);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PaginatedResponse<Order>>> getDeliveryOrders({
    String? status,
    String? deliveryStatus,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getDeliveryOrders(
        status: status,
        deliveryStatus: deliveryStatus,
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
  Future<Result<PaginatedResponse<User>>> getUsers({
    String? role,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getUsers(
        role: role,
        isActive: isActive,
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
  Future<Result<List<City>>> getCities() async {
    try {
      final cities = await remoteDataSource.getCities();
      return Success(cities);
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
}

