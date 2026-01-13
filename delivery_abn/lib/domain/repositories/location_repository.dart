import '../../core/utils/result.dart';
import '../entities/order.dart';

abstract class LocationRepository {
  Future<Result<Location>> getCurrentLocation();
  Future<Result<void>> requestLocationPermission();
  Stream<Result<Location>> watchLocation();
}

