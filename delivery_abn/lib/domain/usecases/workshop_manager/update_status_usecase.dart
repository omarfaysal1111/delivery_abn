import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/workshop_manager_repository.dart';

class UpdateStatusUseCase {
  final WorkshopManagerRepository repository;

  UpdateStatusUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId, String status) async {
    if (requestId.isEmpty || status.isEmpty) {
      return const Error(
        ValidationFailure('Request ID and Status are required'),
      );
    }

    return await repository.updateStatus(requestId, status);
  }
}






