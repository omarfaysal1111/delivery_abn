import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/maintenance_request.dart';
import '../../repositories/workshop_manager_repository.dart';

class MarkDoneUseCase {
  final WorkshopManagerRepository repository;

  MarkDoneUseCase(this.repository);

  Future<Result<MaintenanceRequest>> call(String requestId) async {
    if (requestId.isEmpty) {
      return const Error(
        ValidationFailure('Request ID is required'),
      );
    }

    return await repository.markDone(requestId);
  }
}






