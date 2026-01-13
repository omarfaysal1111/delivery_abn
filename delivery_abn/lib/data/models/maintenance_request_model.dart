import '../../domain/entities/maintenance_request.dart';

class MaintenanceRequestModel extends MaintenanceRequest {
  const MaintenanceRequestModel({
    required super.id,
    super.requestNumber,
    super.customerName,
    super.customerPhone,
    super.address,
    required super.status,
    super.region,
    super.cityId,
    super.cityName,
    super.workshopId,
    super.workshopName,
    super.createdAt,
    super.updatedAt,
    super.notes,
    super.hasDelivery,
  });

  factory MaintenanceRequestModel.fromJson(Map<String, dynamic> json) {
    // Map API response fields to model fields
    // API uses: first_name, last_name, phone_number, neighborhood, city object, etc.
    final firstName = json['first_name']?.toString() ?? '';
    final lastName = json['last_name']?.toString() ?? '';
    final customerName = '$firstName $lastName'.trim();
    
    // Get city name from city object
    final cityObj = json['city'];
    final cityName = cityObj is Map 
        ? (cityObj['city']?.toString() ?? cityObj['name']?.toString())
        : null;
    final cityId = cityObj is Map 
        ? cityObj['id']?.toString()
        : json['city_id']?.toString();
    
    // Get workshop - can be number or object
    final workshopValue = json['workshop'];
    final workshopId = workshopValue is Map
        ? workshopValue['id']?.toString()
        : workshopValue?.toString();
    final workshopName = workshopValue is Map
        ? (workshopValue['workshop']?.toString() ?? workshopValue['name']?.toString())
        : null;
    
    return MaintenanceRequestModel(
      id: json['id']?.toString() ?? '',
      requestNumber: json['external_id']?.toString() ?? json['request_number']?.toString(),
      customerName: customerName.isNotEmpty ? customerName : json['customer_name']?.toString(),
      customerPhone: json['phone_number']?.toString() ?? json['customer_phone']?.toString(),
      address: json['neighborhood']?.toString() ?? json['address']?.toString(),
      status: _parseStatus(json['status']),
      region: json['region']?.toString(),
      cityId: cityId,
      cityName: cityName ?? json['city_name']?.toString(),
      workshopId: workshopId ?? json['workshop_id']?.toString(),
      workshopName: workshopName ?? json['workshop_name']?.toString(),
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      notes: json['complaints']?.toString() ?? json['notes']?.toString(),
      hasDelivery: json['has_delivery'] == true || json['delivery_id'] != null,
    );
  }

  static MaintenanceStatus _parseStatus(dynamic status) {
    if (status == null) return MaintenanceStatus.pending;
    final statusStr = status.toString().toLowerCase();
    switch (statusStr) {
      case 'pending':
        return MaintenanceStatus.pending;
      case 'processing':
        return MaintenanceStatus.processing;
      case 'done':
        return MaintenanceStatus.done;
      default:
        return MaintenanceStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request_number': requestNumber,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'address': address,
      'status': _statusToString(status),
      'region': region,
      'city_id': cityId,
      'workshop_id': workshopId,
      'notes': notes,
    };
  }

  static String _statusToString(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return 'pending';
      case MaintenanceStatus.processing:
        return 'processing';
      case MaintenanceStatus.done:
        return 'done';
    }
  }
}





