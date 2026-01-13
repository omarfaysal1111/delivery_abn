import 'package:equatable/equatable.dart';
import 'order.dart';

class DeliveryWorker extends Equatable {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? region;
  final Location? currentLocation;
  final List<Order>? activeAssignments;

  const DeliveryWorker({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.region,
    this.currentLocation,
    this.activeAssignments,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        region,
        currentLocation,
        activeAssignments,
      ];
}






