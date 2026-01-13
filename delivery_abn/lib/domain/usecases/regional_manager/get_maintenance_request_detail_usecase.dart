import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/regional_manager_repository.dart';

class GetMaintenanceRequestDetailUseCase {
  final RegionalManagerRepository repository;

  GetMaintenanceRequestDetailUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId) async {
    return await repository.getMaintenanceRequestDetail(requestId);
  }
}






