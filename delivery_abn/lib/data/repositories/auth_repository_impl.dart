import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<User>> login(String email, String password) async {
    try {
      final userModel = await remoteDataSource.login(email, password);
      
      // Save user and token locally
      await localDataSource.saveUser(userModel);
      if (userModel.token != null) {
        await localDataSource.saveToken(userModel.token!);
      }

      return Success(userModel);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      // Call API to logout on server (revoke token)
      try {
        await remoteDataSource.logout();
      } catch (e) {
        // Even if API call fails, we should still clear local data
        // This ensures user can logout even if offline or API is down
      }
      
      // Always clear local data regardless of API call result
      await localDataSource.clearUser();
      return const Success(null);
    } on Failure catch (failure) {
      // Still clear local data even if there's a failure
      try {
        await localDataSource.clearUser();
      } catch (_) {
        // Ignore errors when clearing local data
      }
      return Error(failure);
    } catch (e) {
      // Still clear local data even if there's an error
      try {
        await localDataSource.clearUser();
      } catch (_) {
        // Ignore errors when clearing local data
      }
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCurrentUser();
      return Success(user);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveToken(String token) async {
    try {
      await localDataSource.saveToken(token);
      return const Success(null);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}

