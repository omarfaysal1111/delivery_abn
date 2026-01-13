import '../../../core/utils/result.dart';
import '../../../core/errors/failures.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Result<User>> call(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return const Error(
        ValidationFailure('Email and password are required'),
      );
    }

    return await repository.login(email, password);
  }
}

