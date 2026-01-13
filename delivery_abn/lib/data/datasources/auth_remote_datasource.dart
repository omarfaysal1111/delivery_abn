import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return UserModel.fromLoginJson(data);
        } else {
          throw AuthenticationFailure(data['message'] ?? 'Login failed');
        }
      } else {
        throw ServerFailure('Login failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        final message = e.response?.data['message'] ?? 'Invalid email or password';
        throw AuthenticationFailure(message);
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      final response = await dio.post(ApiConstants.logout);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return; // Logout successful
        } else {
          throw ServerFailure(data['message'] ?? 'Logout failed');
        }
      } else {
        throw ServerFailure('Logout failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        // Token might already be invalid, which is fine for logout
        return;
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}

