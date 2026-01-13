import 'package:delivery_abn/domain/entities/paginated_response.dart';

import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/general_distributor_repository.dart';

class GetMaintenanceRequestsUseCase {
  final GeneralDistributorRepository repository;

  GetMaintenanceRequestsUseCase(this.repository);

  Future<Result<PaginatedResponse<MaintenanceRequest>>> call({
    String? status,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getMaintenanceRequests(
      status: status,
      unassigned: unassigned,
      page: page,
      perPage: perPage,
    );
  }
}





