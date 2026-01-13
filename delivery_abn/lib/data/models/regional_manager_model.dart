import '../../domain/entities/regional_manager.dart';

class RegionalManagerModel extends RegionalManager {
  const RegionalManagerModel({
    required super.id,
    required super.name,
    super.email,
    super.phone,
    required super.region,
    super.totalRequests,
    super.completedRequests,
    super.pendingRequests,
    super.performanceScore,
  });

  factory RegionalManagerModel.fromJson(Map<String, dynamic> json) {
    return RegionalManagerModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      region: json['region'] ?? '',
      totalRequests: json['total_requests'] as int?,
      completedRequests: json['completed_requests'] as int?,
      pendingRequests: json['pending_requests'] as int?,
      performanceScore: json['performance_score'] != null
          ? (json['performance_score'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'region': region,
      'total_requests': totalRequests,
      'completed_requests': completedRequests,
      'pending_requests': pendingRequests,
      'performance_score': performanceScore,
    };
  }
}






