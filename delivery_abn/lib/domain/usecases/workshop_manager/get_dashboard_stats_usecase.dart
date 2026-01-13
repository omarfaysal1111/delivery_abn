import '../../../core/utils/result.dart';
import '../../entities/dashboard_stats.dart';
import '../../repositories/workshop_manager_repository.dart';

class GetDashboardStatsUseCase {
  final WorkshopManagerRepository repository;

  GetDashboardStatsUseCase(this.repository);

  Future<Result<DashboardStats>> call() async {
    return await repository.getDashboard();
  }
}






