import '../../../core/utils/result.dart';
import '../../entities/regional_manager.dart';
import '../../repositories/general_distributor_repository.dart';

class GetRegionalManagersUseCase {
  final GeneralDistributorRepository repository;

  GetRegionalManagersUseCase(this.repository);

  Future<Result<List<RegionalManager>>> call() async {
    return await repository.getRegionalManagers();
  }
}






