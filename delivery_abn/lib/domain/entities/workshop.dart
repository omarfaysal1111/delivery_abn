import 'package:equatable/equatable.dart';

class Workshop extends Equatable {
  final String id;
  final String name;
  final String? region;
  final String? cityId;

  const Workshop({
    required this.id,
    required this.name,
    this.region,
    this.cityId,
  });

  @override
  List<Object?> get props => [id, name, region, cityId];
}






