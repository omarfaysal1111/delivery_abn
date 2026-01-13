import 'package:delivery_abn/domain/entities/paginated_response.dart';

import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/general_distributor_repository.dart';

class GetDoneRequestsUseCase {
  final GeneralDistributorRepository repository;

  GetDoneRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getDoneRequests(page: page, perPage: perPage);
  }
}





