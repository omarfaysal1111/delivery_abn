import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getAssignedOrders({String? status});
  Future<OrderModel> startTrip(String orderId);
  Future<OrderModel> confirmArrival(String orderId, String photoPath);
  Future<void> updateLocation(
    String orderId,
    double latitude,
    double longitude, {
    double? accuracy,
    double? speed,
    double? heading,
  });
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio dio;

  OrderRemoteDataSourceImpl(this.dio);

  @override
  Future<List<OrderModel>> getAssignedOrders({String? status}) async {
    try {
      // Build query parameters
      final queryParams = <String, dynamic>{};
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status; // received, shipped, delivered
      }

      final response = await dio.get(
        ApiConstants.deliveryWorkerOrders,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> orders = data['data'];
          return orders.map((json) => OrderModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch orders: ${response.statusMessage}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        throw AuthenticationFailure('Unauthorized. Please login again.');
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<OrderModel> startTrip(String orderId) async {
    try {
      // Update status from 'received' to 'shipped'
      final response = await dio.put(
        ApiConstants.deliveryWorkerUpdateOrderStatus.replaceAll(
          '{id}',
          orderId,
        ),
        data: {'delivery_status': 'shipped'},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to start trip');
        }
      } else {
        throw ServerFailure('Failed to start trip: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        throw AuthenticationFailure('Unauthorized. Please login again.');
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<OrderModel> confirmArrival(String orderId, String photoPath) async {
    try {
      // Step 1: Upload photo
      final formData = FormData.fromMap({
        'photo': await MultipartFile.fromFile(photoPath),
        'photo_type':
            'delivery', // Required by backend - must be 'delivery', 'installation', or 'signature'
      });

      final photoResponse = await dio.post(
        ApiConstants.deliveryWorkerUploadPhoto.replaceAll('{id}', orderId),
        data: formData,
      );

      if (photoResponse.statusCode != 200) {
        final errorMessage =
            photoResponse.data['message'] ?? 'Failed to upload photo';
        throw ServerFailure(errorMessage);
      }

      // Step 2: Update status to 'delivered' after photo upload
      // Note: The backend might already update status to 'delivered' if photo_type is 'delivery'
      // So this step might be redundant, but keeping it for safety
      final statusResponse = await dio.put(
        ApiConstants.deliveryWorkerUpdateOrderStatus.replaceAll(
          '{id}',
          orderId,
        ),
        data: {'delivery_status': 'delivered'},
      );

      if (statusResponse.statusCode == 200) {
        final data = statusResponse.data;
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        }
      }

      // Fallback: Fetch the updated order
      final orderResponse = await dio.get(
        ApiConstants.deliveryWorkerOrderDetail.replaceAll('{id}', orderId),
      );

      if (orderResponse.statusCode == 200) {
        final orderData = orderResponse.data;
        if (orderData['success'] == true && orderData['data'] != null) {
          return OrderModel.fromJson(orderData['data']);
        }
      }

      throw ServerFailure(
        'Failed to get updated order after confirming arrival',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 400) {
        // Bad request - likely validation error
        final errorMessage =
            e.response?.data['message'] ??
            e.response?.data['errors']?.toString() ??
            'Invalid request. Please check your data.';
        throw ServerFailure(errorMessage);
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        throw AuthenticationFailure('Unauthorized. Please login again.');
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> updateLocation(
    String orderId,
    double latitude,
    double longitude, {
    double? accuracy,
    double? speed,
    double? heading,
  }) async {
    try {
      // According to new API: POST /api/delivery-worker/location
      // Body: {"latitude": 24.7136, "longitude": 46.6753}
      // Note: orderId is not needed for location updates per new API spec
      await dio.post(
        ApiConstants.deliveryWorkerUpdateLocation,
        data: {'latitude': latitude, 'longitude': longitude},
      );
    } on DioException {
      // Silently fail for location updates to not interrupt the app
      // You might want to log this instead
    } catch (_) {
      // Silently fail
    }
  }
}
