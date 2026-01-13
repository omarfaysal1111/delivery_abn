import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;

  OrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<List<Order>>> getAssignedOrders({String? status}) async {
    try {
      final orders = await remoteDataSource.getAssignedOrders(status: status);
      return Success(orders);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Order>> startTrip(String orderId) async {
    try {
      final order = await remoteDataSource.startTrip(orderId);
      return Success(order);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Order>> confirmArrival(String orderId, String photoPath) async {
    try {
      final order = await remoteDataSource.confirmArrival(orderId, photoPath);
      return Success(order);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateLocation(
    String orderId,
    double latitude,
    double longitude, {
    double? accuracy,
    double? speed,
    double? heading,
  }) async {
    try {
      await remoteDataSource.updateLocation(
        orderId,
        latitude,
        longitude,
        accuracy: accuracy,
        speed: speed,
        heading: heading,
      );
      return const Success(null);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      // Location updates can fail silently
      return const Success(null);
    }
  }
}

