import '../../../core/utils/result.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/admin_manager_repository.dart';

class AssignToCityUseCase {
  final AdminManagerRepository repository;

  AssignToCityUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId, String cityId) async {
    return await repository.assignToCity(requestId, cityId);
  }
}






