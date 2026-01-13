import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../repositories/order_repository.dart';

class StartTripUseCase {
  final OrderRepository repository;

  StartTripUseCase(this.repository);

  Future<Result<Order>> call(String orderId) async {
    if (orderId.isEmpty) {
      return const Error(
        ValidationFailure('Order ID is required'),
      );
    }

    return await repository.startTrip(orderId);
  }
}

