import 'package:equatable/equatable.dart';

enum OrderStatus {
  received,    // received
  shipped,     // shipped (in progress)
  delivered,   // delivered
  cancelled,
}

class Location extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;
  final double? accuracy;
  final double? speed;
  final double? heading;

  const Location({
    required this.latitude,
    required this.longitude,
    this.address,
    this.accuracy,
    this.speed,
    this.heading,
  });

  @override
  List<Object?> get props => [latitude, longitude, address, accuracy, speed, heading];
}

class Order extends Equatable {
  final String id;
  final String orderId;  // order_id from API
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String address;
  final OrderStatus deliveryStatus;
  final String? deliveryType;
  final String? deliveryDate;
  final String? deliveryTime;
  final String? deliveryId;  // delivery_id from API
  final String? area;
  final double? total;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? notes;

  const Order({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.address,
    required this.deliveryStatus,
    this.deliveryType,
    this.deliveryDate,
    this.deliveryTime,
    this.deliveryId,
    this.area,
    this.total,
    this.createdAt,
    this.updatedAt,
    this.notes,
  });

  // Helper getter for backward compatibility
  String get orderNumber => orderId;
  
  // Helper getter for status (maps to old status field)
  OrderStatus get status => deliveryStatus;

  @override
  List<Object?> get props => [
        id,
        orderId,
        customerName,
        customerEmail,
        customerPhone,
        address,
        deliveryStatus,
        deliveryType,
        deliveryDate,
        deliveryTime,
        deliveryId,
        area,
        total,
        createdAt,
        updatedAt,
        notes,
      ];
}

