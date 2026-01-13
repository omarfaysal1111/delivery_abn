import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/admin_manager_repository.dart';

class GetMaintenanceRequestDetailUseCase {
  final AdminManagerRepository repository;

  GetMaintenanceRequestDetailUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId) async {
    return await repository.getMaintenanceRequestDetail(requestId);
  }
}






