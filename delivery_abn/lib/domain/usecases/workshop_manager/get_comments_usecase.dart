import '../../../core/utils/result.dart';
import '../../entities/comment.dart';
import '../../repositories/workshop_manager_repository.dart';

class GetCommentsUseCase {
  final WorkshopManagerRepository repository;

  GetCommentsUseCase(this.repository);

  Future<Result<List<Comment>>> call(String requestId) async {
    return await repository.getComments(requestId);
  }
}






