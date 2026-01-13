import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int? totalRequests;
  final int? pendingRequests;
  final int? processingRequests;
  final int? doneRequests;
  final int? unassignedRequests;
  final int? totalDeliveries;
  final int? pendingDeliveries;
  final int? receivedDeliveries;
  final int? shippedDeliveries;
  final int? deliveredDeliveries;
  final int? totalUsers;
  final int? activeUsers;
  final int? totalCities;
  final int? totalWorkshops;

  const DashboardStats({
    this.totalRequests,
    this.pendingRequests,
    this.processingRequests,
    this.doneRequests,
    this.unassignedRequests,
    this.totalDeliveries,
    this.pendingDeliveries,
    this.receivedDeliveries,
    this.shippedDeliveries,
    this.deliveredDeliveries,
    this.totalUsers,
    this.activeUsers,
    this.totalCities,
    this.totalWorkshops,
  });

  @override
  List<Object?> get props => [
        totalRequests,
        pendingRequests,
        processingRequests,
        doneRequests,
        unassignedRequests,
        totalDeliveries,
        pendingDeliveries,
        receivedDeliveries,
        shippedDeliveries,
        deliveredDeliveries,
        totalUsers,
        activeUsers,
        totalCities,
        totalWorkshops,
      ];
}






