import '../../../core/utils/result.dart';
import '../../entities/city.dart';
import '../../repositories/admin_manager_repository.dart';

class GetCitiesUseCase {
  final AdminManagerRepository repository;

  GetCitiesUseCase(this.repository);

  Future<Result<List<City>>> call() async {
    return await repository.getCities();
  }
}






