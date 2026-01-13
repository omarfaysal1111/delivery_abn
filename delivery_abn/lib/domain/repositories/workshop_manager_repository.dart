import '../../core/utils/result.dart';
import '../entities/dashboard_stats.dart';
import '../entities/maintenance_request.dart';
import '../entities/comment.dart';
import '../entities/paginated_response.dart';

abstract class WorkshopManagerRepository {
  Future<Result<DashboardStats>> getDashboard();
  Future<Result<PaginatedResponse<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<Result<MaintenanceRequest>> getMaintenanceRequestDetail(String id);
  Future<Result<MaintenanceRequest>> updateStatus(String requestId, String status);
  Future<Result<MaintenanceRequest>> markDone(String requestId);
  Future<Result<List<Comment>>> getComments(String requestId);
  Future<Result<Comment>> addComment(String requestId, String comment);
}

