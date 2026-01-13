import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../repositories/general_distributor_repository.dart';

class AssignOrderToCityUseCase {
  final GeneralDistributorRepository repository;

  AssignOrderToCityUseCase(this.repository);

  Future<Result<Order>> call(String orderId, String cityId, String deliveryType) async {
    if (orderId == "" || cityId == "" || deliveryType == "") {
      return const Error(
        ValidationFailure('Order ID, City ID, and Delivery Type are required'),
      );
    }

    return await repository.assignOrderToCity(orderId, cityId, deliveryType);
  }
}
