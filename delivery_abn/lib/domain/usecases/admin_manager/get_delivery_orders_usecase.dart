import '../../../core/utils/result.dart';
import '../../entities/order.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/admin_manager_repository.dart';

class GetDeliveryOrdersUseCase {
  final AdminManagerRepository repository;

  GetDeliveryOrdersUseCase(this.repository);

  Future<Result<PaginatedResponse<Order>>> call({
    String? status,
    String? deliveryStatus,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getDeliveryOrders(
      status: status,
      deliveryStatus: deliveryStatus,
      page: page,
      perPage: perPage,
    );
  }
}

