import '../../../core/utils/result.dart';
import '../../entities/user.dart';
import '../../entities/paginated_response.dart';
import '../../repositories/admin_manager_repository.dart';

class GetUsersUseCase {
  final AdminManagerRepository repository;

  GetUsersUseCase(this.repository);

  Future<Result<PaginatedResponse<User>>> call({
    String? role,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  }) async {
    return await repository.getUsers(
      role: role,
      isActive: isActive,
      page: page,
      perPage: perPage,
    );
  }
}

