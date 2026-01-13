import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../repositories/general_distributor_repository.dart';

class CreateDeliveryUseCase {
  final GeneralDistributorRepository repository;

  CreateDeliveryUseCase(this.repository);

  Future<Result<Order>> call({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    if (requestId.isEmpty || deliveryWorkerId.isEmpty) {
      return const Error(
        ValidationFailure('Request ID and Delivery Worker ID are required'),
      );
    }

    return await repository.createDelivery(
      requestId: requestId,
      deliveryWorkerId: deliveryWorkerId,
      deliveryDate: deliveryDate,
      deliveryTime: deliveryTime,
    );
  }
}






