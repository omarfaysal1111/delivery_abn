import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/regional_manager_repository.dart';

class GetMaintenanceRequestsUseCase {
  final RegionalManagerRepository repository;

  GetMaintenanceRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getMaintenanceRequests(
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

