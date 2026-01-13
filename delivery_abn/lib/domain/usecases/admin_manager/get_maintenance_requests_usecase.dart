import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/admin_manager_repository.dart';

class GetMaintenanceRequestsUseCase {
  final AdminManagerRepository repository;

  GetMaintenanceRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    String? status,
    String? region,
    String? workshop,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getMaintenanceRequests(
      status: status,
      region: region,
      workshop: workshop,
      unassigned: unassigned,
      page: page,
      perPage: perPage,
    );
  }
}

