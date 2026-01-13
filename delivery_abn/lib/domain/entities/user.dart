import 'package:equatable/equatable.dart';
import '../../core/constants/user_roles.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? token;
  final UserRole role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.token,
    required this.role,
  });

  @override
  List<Object?> get props => [id, name, email, phone, token, role];
}

