import 'package:delivery_abn/data/models/dashboard_stats_model.dart';

import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/maintenance_request.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/regional_manager.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/paginated_response.dart';
import '../../domain/repositories/general_distributor_repository.dart';
import '../datasources/general_distributor_remote_datasource.dart';

class GeneralDistributorRepositoryImpl implements GeneralDistributorRepository {
  final GeneralDistributorRemoteDataSource remoteDataSource;

  GeneralDistributorRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<DashboardStatsModel>> getDashboard() async {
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
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getMaintenanceRequests(
        status: status,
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
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getUnassignedRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await remoteDataSource.getUnassignedRequests(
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
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(
    String id,
  ) async {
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
  Future<Result<MaintenanceRequest>> assignToCity(
    String requestId,
    String cityId,
  ) async {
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
  Future<Result<List<RegionalManager>>> getRegionalManagers() async {
    try {
      final managers = await remoteDataSource.getRegionalManagers();
      return Success(managers);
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
  Future<Result<Order>> assignOrderToCity(String orderId, String cityId, String deliveryType) async {
    try {
      final order = await remoteDataSource.assignOrderToCity(orderId, cityId, deliveryType);
      return Success(order);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
