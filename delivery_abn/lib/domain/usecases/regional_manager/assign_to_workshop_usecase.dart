import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/regional_manager_repository.dart';

class AssignToWorkshopUseCase {
  final RegionalManagerRepository repository;

  AssignToWorkshopUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId, String workshopId) async {
    if (requestId.isEmpty || workshopId.isEmpty) {
      return const Error(
        ValidationFailure('Request ID and Workshop ID are required'),
      );
    }

    return await repository.assignToWorkshop(requestId, workshopId);
  }
}






