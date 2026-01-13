import '../../../core/utils/result.dart';
import '../../entities/order.dart';
import '../../repositories/order_repository.dart';

class GetOrdersUseCase {
  final OrderRepository repository;

  GetOrdersUseCase(this.repository);

  Future<Result<List<Order>>> call({String? status}) async {
    return await repository.getAssignedOrders(status: status);
  }
}

