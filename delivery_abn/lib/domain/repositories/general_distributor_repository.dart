import 'package:delivery_abn/data/models/dashboard_stats_model.dart';

import '../../core/utils/result.dart';
import '../entities/dashboard_stats.dart';
import '../entities/maintenance_request.dart';
import '../entities/order.dart';
import '../entities/regional_manager.dart';
import '../entities/city.dart';
import '../entities/paginated_response.dart';

abstract class GeneralDistributorRepository {
  Future<Result<DashboardStatsModel>> getDashboard();
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getUnassignedRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(String id);
  Future<Result<MaintenanceRequest>> assignToCity(
    String requestId,
    String cityId,
  );
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<Result<Order>> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  });
  Future<Result<List<RegionalManager>>> getRegionalManagers();
  Future<Result<List<City>>> getCities();
  Future<Result<PaginatedResponse<Order>>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<Order>> assignOrderToCity(String orderId, String cityId, String deliveryType);
}
