import '../../../core/utils/result.dart';
import '../../entities/order.dart';
import '../../repositories/location_repository.dart';

class GetCurrentLocationUseCase {
  final LocationRepository repository;

  GetCurrentLocationUseCase(this.repository);

  Future<Result<Location>> call() async {
    return await repository.getCurrentLocation();
  }
}

