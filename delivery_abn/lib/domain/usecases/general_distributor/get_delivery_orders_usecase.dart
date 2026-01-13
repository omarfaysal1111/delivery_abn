import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/order.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/general_distributor_repository.dart';

class GetDeliveryOrdersUseCase {
  final GeneralDistributorRepository repository;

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




