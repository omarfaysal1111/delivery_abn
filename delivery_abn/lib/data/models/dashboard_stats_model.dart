import '../../domain/entities/dashboard_stats.dart';

class DashboardStatsModel extends DashboardStats {
  const DashboardStatsModel({
    super.totalRequests,
    super.pendingRequests,
    super.processingRequests,
    super.doneRequests,
    super.unassignedRequests,
    super.totalDeliveries,
    super.pendingDeliveries,
    super.receivedDeliveries,
    super.shippedDeliveries,
    super.deliveredDeliveries,
    super.totalUsers,
    super.activeUsers,
    super.totalCities,
    super.totalWorkshops,
  });
  //44267

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    // Map API field names to model fields - support both old and new API formats
    return DashboardStatsModel(
      totalRequests: json['total_maintenance_requests'] as int? ?? json['total_requests'] as int?,
      pendingRequests: json['pending_requests'] as int?,
      processingRequests: json['processing_requests'] as int? ?? json['assigned_maintenance'] as int?,
      doneRequests: json['done_maintenance'] as int? ?? json['done_requests'] as int?,
      unassignedRequests: json['unassigned_maintenance'] as int? ?? json['unassigned_requests'] as int?,
      totalDeliveries: json['total_deliveries'] as int?,
      pendingDeliveries: json['pending_deliveries'] as int?,
      receivedDeliveries: json['received_deliveries'] as int?,
      shippedDeliveries: json['shipped_deliveries'] as int?,
      deliveredDeliveries: json['delivered_deliveries'] as int?,
      totalUsers: json['total_users'] as int?,
      activeUsers: json['active_users'] as int?,
      totalCities: json['total_cities'] as int?,
      totalWorkshops: json['total_workshops'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_requests': totalRequests,
      'pending_requests': pendingRequests,
      'processing_requests': processingRequests,
      'done_requests': doneRequests,
      'unassigned_requests': unassignedRequests,
      'total_deliveries': totalDeliveries,
      'pending_deliveries': pendingDeliveries,
      'received_deliveries': receivedDeliveries,
      'shipped_deliveries': shippedDeliveries,
      'delivered_deliveries': deliveredDeliveries,
      'total_users': totalUsers,
      'active_users': activeUsers,
      'total_cities': totalCities,
      'total_workshops': totalWorkshops,
    };
  }
}

