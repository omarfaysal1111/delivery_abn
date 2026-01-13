import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/comment.dart';
import '../../repositories/workshop_manager_repository.dart';

class AddCommentUseCase {
  final WorkshopManagerRepository repository;

  AddCommentUseCase(this.repository);

  Future<Result<Comment>> call(String requestId, String comment) async {
    if (requestId.isEmpty || comment.trim().isEmpty) {
      return const Error(
        ValidationFailure('Request ID and Comment are required'),
      );
    }

    return await repository.addComment(requestId, comment.trim());
  }
}






