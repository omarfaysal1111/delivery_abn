import 'package:delivery_abn/data/models/dashboard_stats_model.dart';

import '../../../core/utils/result.dart';
import '../../entities/dashboard_stats.dart';
import '../../repositories/general_distributor_repository.dart';

class GetDashboardStatsUseCase {
  final GeneralDistributorRepository repository;

  GetDashboardStatsUseCase(this.repository);

  Future<Result<DashboardStatsModel>> call() async {
    return await repository.getDashboard();
  }
}




