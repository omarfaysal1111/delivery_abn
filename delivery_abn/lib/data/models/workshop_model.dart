import '../../domain/entities/workshop.dart';

class WorkshopModel extends Workshop {
  const WorkshopModel({
    required super.id,
    required super.name,
    super.region,
    super.cityId,
  });

  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      region: json['region']?.toString(),
      cityId: json['city_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'city_id': cityId,
    };
  }
}






