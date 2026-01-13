import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/regional_manager_repository.dart';

class GetAssignedRequestsUseCase {
  final RegionalManagerRepository repository;

  GetAssignedRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getAssignedRequests(
      page: page,
      perPage: perPage,
    );
  }
}

