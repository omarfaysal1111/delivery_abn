import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getCurrentUser();
  Future<void> clearUser();
  Future<void> saveToken(String token);
  Future<String?> getToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl(this.sharedPreferences);

  static const String _userKey = 'user';
  static const String _tokenKey = 'token';

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await sharedPreferences.setString(_userKey, userJson);
    } catch (e) {
      throw ServerFailure('Failed to save user: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final userString = sharedPreferences.getString(_userKey);
      if (userString == null) return null;
      
      final userJson = jsonDecode(userString) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } catch (e) {
      throw ServerFailure('Failed to get user: $e');
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await sharedPreferences.remove(_userKey);
      await sharedPreferences.remove(_tokenKey);
    } catch (e) {
      throw ServerFailure('Failed to clear user: $e');
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await sharedPreferences.setString(_tokenKey, token);
    } catch (e) {
      throw ServerFailure('Failed to save token: $e');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return sharedPreferences.getString(_tokenKey);
    } catch (e) {
      throw ServerFailure('Failed to get token: $e');
    }
  }
}

