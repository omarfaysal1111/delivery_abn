import '../../domain/entities/user.dart';
import '../../core/constants/user_roles.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    super.token,
    required super.role,
  });

  // Factory constructor for login response
  // New API format: {success: true, token: "...", user: {id, name, email, role, city, workshop_id}}
  // Old format support: {success: true, token: "...", user: {..., worker: {phone, ...}}}
  factory UserModel.fromLoginJson(Map<String, dynamic> json) {
    final userData = json['user'] ?? json;
    final workerData = userData['worker'] ?? {};
    
    // New API format: phone might be in user object or worker object, or might not exist
    // For delivery workers, phone might be in a nested structure
    String phone = '';
    if (workerData['phone'] != null) {
      phone = workerData['phone'].toString();
    } else if (userData['phone'] != null) {
      phone = userData['phone'].toString();
    }
    
    return UserModel(
      id: userData['id']?.toString() ?? '',
      name: userData['name'] ?? workerData['name'] ?? '',
      email: userData['email'] ?? '',
      phone: phone,
      token: json['token'], // Token is at root level in login response
      role: UserRole.fromString(userData['role']),
    );
  }

  // Factory constructor for user profile response
  // API returns: {success: true, user: {...}}
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final userData = json['user'] ?? json;
    final workerData = userData['worker'] ?? {};
    
    // New API format: phone might be in user object or worker object
    String phone = '';
    if (workerData['phone'] != null) {
      phone = workerData['phone'].toString();
    } else if (userData['phone'] != null) {
      phone = userData['phone'].toString();
    }
    
    return UserModel(
      id: userData['id']?.toString() ?? '',
      name: userData['name'] ?? workerData['name'] ?? '',
      email: userData['email'] ?? '',
      phone: phone,
      token: null, // Token not included in profile response
      role: UserRole.fromString(userData['role']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.value,
      if (token != null) 'token': token,
    };
  }
}

