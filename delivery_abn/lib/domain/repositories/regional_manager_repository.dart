import '../../core/utils/result.dart';
import '../entities/dashboard_stats.dart';
import '../entities/maintenance_request.dart';
import '../entities/order.dart';
import '../entities/workshop.dart';
import '../entities/delivery_worker.dart';
import '../entities/paginated_response.dart';

abstract class RegionalManagerRepository {
  Future<Result<DashboardStats>> getDashboard();
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getAssignedRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(String id);
  Future<Result<MaintenanceRequest>> assignToWorkshop(String requestId, String workshopId);
  Future<Result<Order>> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  });
  Future<Result<PaginatedResponse<Order>>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<Order>> assignToWorker(
    String orderId,
    String deliveryId,
    String workerId,
    String deliveryDate,
    String deliveryTime,
  );
  Future<Result<List<Workshop>>> getWorkshops();
  Future<Result<List<DeliveryWorker>>> getDeliveryWorkers();
  Future<Result<List<DeliveryWorker>>> getWorkers();
  Future<Result<Map<String, dynamic>>> getWorkerLocation(String workerId);
  Future<Result<List<Order>>> getWorkerAssignments(String workerId);
}

