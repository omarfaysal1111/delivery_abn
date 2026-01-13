import '../../domain/entities/delivery_worker.dart';
import '../../domain/entities/order.dart';

class DeliveryWorkerModel extends DeliveryWorker {
  const DeliveryWorkerModel({
    required super.id,
    required super.name,
    super.phone,
    super.email,
    super.region,
    super.currentLocation,
    super.activeAssignments,
  });

  factory DeliveryWorkerModel.fromJson(Map<String, dynamic> json) {
    Location? location;
    if (json['current_location'] != null) {
      final locData = json['current_location'] as Map<String, dynamic>;
      location = Location(
        latitude: (locData['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (locData['longitude'] as num?)?.toDouble() ?? 0.0,
      );
    }

    List<Order>? assignments;
    // Note: active_assignments parsing would need OrderModel
    // For now, we'll leave it null as it's optional
    // if (json['active_assignments'] != null) {
    //   final List<dynamic> assignmentsData = json['active_assignments'];
    //   assignments = assignmentsData.map((o) => OrderModel.fromJson(o)).toList();
    // }

    return DeliveryWorkerModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      region: json['region']?.toString(),
      currentLocation: location,
      activeAssignments: assignments,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'region': region,
      'current_location': currentLocation != null
          ? {
              'latitude': currentLocation!.latitude,
              'longitude': currentLocation!.longitude,
            }
          : null,
      'active_assignments': activeAssignments,
    };
  }
}

