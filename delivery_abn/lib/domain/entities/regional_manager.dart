import 'package:equatable/equatable.dart';

class RegionalManager extends Equatable {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String region;
  final int? totalRequests;
  final int? completedRequests;
  final int? pendingRequests;
  final double? performanceScore;

  const RegionalManager({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.region,
    this.totalRequests,
    this.completedRequests,
    this.pendingRequests,
    this.performanceScore,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        region,
        totalRequests,
        completedRequests,
        pendingRequests,
        performanceScore,
      ];
}






