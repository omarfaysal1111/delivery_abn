import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../repositories/order_repository.dart';

class ConfirmArrivalUseCase {
  final OrderRepository repository;

  ConfirmArrivalUseCase(this.repository);

  Future<Result<Order>> call(String orderId, String photoPath) async {
    if (orderId.isEmpty) {
      return const Error(
        ValidationFailure('Order ID is required'),
      );
    }

    if (photoPath.isEmpty) {
      return const Error(
        ValidationFailure('Photo is required to confirm arrival'),
      );
    }

    return await repository.confirmArrival(orderId, photoPath);
  }
}

