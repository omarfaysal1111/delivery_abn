import '../../core/utils/result.dart';
import '../entities/order.dart';
import '../entities/user.dart';

abstract class OrderRepository {
  Future<Result<List<Order>>> getAssignedOrders({String? status});
  Future<Result<Order>> startTrip(String orderId);
  Future<Result<Order>> confirmArrival(String orderId, String photoPath);
  Future<Result<void>> updateLocation(
    String orderId,
    double latitude,
    double longitude, {
    double? accuracy,
    double? speed,
    double? heading,
  });
}

