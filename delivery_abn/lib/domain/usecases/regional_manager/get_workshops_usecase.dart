import '../../../core/utils/result.dart';
import '../../entities/workshop.dart';
import '../../repositories/regional_manager_repository.dart';

class GetWorkshopsUseCase {
  final RegionalManagerRepository repository;

  GetWorkshopsUseCase(this.repository);

  Future<Result<List<Workshop>>> call() async {
    return await repository.getWorkshops();
  }
}






