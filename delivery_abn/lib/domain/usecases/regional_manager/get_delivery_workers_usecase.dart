import '../../../core/utils/result.dart';
import '../../entities/delivery_worker.dart';
import '../../repositories/regional_manager_repository.dart';

class GetDeliveryWorkersUseCase {
  final RegionalManagerRepository repository;

  GetDeliveryWorkersUseCase(this.repository);

  Future<Result<List<DeliveryWorker>>> call() async {
    return await repository.getDeliveryWorkers();
  }
}






