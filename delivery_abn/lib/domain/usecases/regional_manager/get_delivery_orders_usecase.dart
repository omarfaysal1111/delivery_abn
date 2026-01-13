import '../../../core/utils/result.dart';
import '../../entities/order.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/regional_manager_repository.dart';

class GetDeliveryOrdersUseCase {
  final RegionalManagerRepository repository;

  GetDeliveryOrdersUseCase(this.repository);

  Future<Result<PaginatedResponse<Order>>> call({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getDeliveryOrders(
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

