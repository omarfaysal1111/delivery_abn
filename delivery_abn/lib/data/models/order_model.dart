import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.orderId,
    required super.customerName,
    required super.customerEmail,
    required super.customerPhone,
    required super.address,
    required super.deliveryStatus,
    super.deliveryType,
    super.deliveryDate,
    super.deliveryTime,
    super.deliveryId,
    super.area,
    super.total,
    super.createdAt,
    super.updatedAt,
    super.notes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      orderId: json['order_id']?.toString() ?? '',
      customerName: json['customer_name'] ?? '',
      customerEmail: json['customer_email'] ?? '',
      customerPhone: json['phone'] ?? '',
      address: json['address'] ?? '',
      deliveryStatus: _parseStatus(json['delivery_status']),
      deliveryType: json['delivery_type'],
      deliveryDate: json['delivery_date'],
      deliveryTime: json['delivery_time'],
      deliveryId: json['delivery_id']?.toString(),
      area: json['area'],
      total:
          json['total'] != null
              ? double.tryParse(json['total'].toString())
              : null,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      notes: json['notes'],
    );
  }

  static OrderStatus _parseStatus(dynamic status) {
    if (status == null) return OrderStatus.received;

    final statusStr = status.toString().toLowerCase();
    switch (statusStr) {
      case 'received':
        return OrderStatus.received;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.received;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'phone': customerPhone,
      'address': address,
      'delivery_status': _statusToString(deliveryStatus),
      if (deliveryType != null) 'delivery_type': deliveryType,
      if (deliveryDate != null) 'delivery_date': deliveryDate,
      if (deliveryTime != null) 'delivery_time': deliveryTime,
      if (deliveryId != null) 'delivery_id': deliveryId,
      if (area != null) 'area': area,
      if (total != null) 'total': total,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (notes != null) 'notes': notes,
    };
  }

  static String _statusToString(OrderStatus status) {
    switch (status) {
      case OrderStatus.received:
        return 'received';
      case OrderStatus.shipped:
        return 'shipped';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }
}
