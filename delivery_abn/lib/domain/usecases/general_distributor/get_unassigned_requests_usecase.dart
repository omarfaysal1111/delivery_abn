import 'package:delivery_abn/domain/entities/paginated_response.dart';

import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/general_distributor_repository.dart';

class GetUnassignedRequestsUseCase {
  final GeneralDistributorRepository repository;

  GetUnassignedRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getUnassignedRequests(page: page, perPage: perPage);
  }
}





