import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../repositories/regional_manager_repository.dart';

class AssignToWorkerUseCase {
  final RegionalManagerRepository repository;

  AssignToWorkerUseCase(this.repository);

  Future<Result<Order>> call(
    String orderId,
    String deliveryId,
    String workerId,
    String deliveryDate,
    String deliveryTime,
  ) async {
    if (orderId.isEmpty || deliveryId.isEmpty || workerId.isEmpty) {
      return const Error(
        ValidationFailure('Order ID, Delivery ID and Worker ID are required'),
      );
    }

    if (deliveryDate.isEmpty || deliveryTime.isEmpty) {
      return const Error(
        ValidationFailure('Delivery date and time are required'),
      );
    }

    return await repository.assignToWorker(
      orderId,
      deliveryId,
      workerId,
      deliveryDate,
      deliveryTime,
    );
  }
}


