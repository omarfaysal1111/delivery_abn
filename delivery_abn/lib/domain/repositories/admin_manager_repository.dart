import '../../core/utils/result.dart';
import '../entities/dashboard_stats.dart';
import '../entities/maintenance_request.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../entities/city.dart';
import '../entities/workshop.dart';
import '../entities/paginated_response.dart';

abstract class AdminManagerRepository {
  Future<Result<DashboardStats>> getDashboard();
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    String? region,
    String? workshop,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(String id);
  Future<Result<MaintenanceRequest>> assignToCity(String requestId, String cityId);
  Future<Result<PaginatedResponse<Order>>> getDeliveryOrders({
    String? status,
    String? deliveryStatus,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<PaginatedResponse<User>>> getUsers({
    String? role,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<List<City>>> getCities();
  Future<Result<List<Workshop>>> getWorkshops();
}

