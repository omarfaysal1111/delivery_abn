import 'package:equatable/equatable.dart';

enum MaintenanceStatus {
  pending,
  processing,
  done,
}

class MaintenanceRequest extends Equatable {
  final String id;
  final String? requestNumber;
  final String? customerName;
  final String? customerPhone;
  final String? address;
  final MaintenanceStatus status;
  final String? region;
  final String? cityId;
  final String? cityName;
  final String? workshopId;
  final String? workshopName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final bool hasDelivery;

  const MaintenanceRequest({
    required this.id,
    this.requestNumber,
    this.customerName,
    this.customerPhone,
    this.address,
    required this.status,
    this.region,
    this.cityId,
    this.cityName,
    this.workshopId,
    this.workshopName,
    this.createdAt,
    this.updatedAt,
    this.notes,
    this.hasDelivery = false,
  });

  @override
  List<Object?> get props => [
        id,
        requestNumber,
        customerName,
        customerPhone,
        address,
        status,
        region,
        cityId,
        cityName,
        workshopId,
        workshopName,
        createdAt,
        updatedAt,
        notes,
        hasDelivery,
      ];
}






