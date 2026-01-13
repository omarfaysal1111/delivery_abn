import 'package:equatable/equatable.dart';

class City extends Equatable {
  final String id;
  final String name;
  final String? region;

  const City({
    required this.id,
    required this.name,
    this.region,
  });

  @override
  List<Object?> get props => [id, name, region];
}






