import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/pagination_info.dart';
import '../../domain/entities/paginated_response.dart';
import '../models/maintenance_request_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/order_model.dart';
import '../models/workshop_model.dart';
import '../models/delivery_worker_model.dart';

abstract class RegionalManagerRemoteDataSource {
  Future<DashboardStatsModel> getDashboard();
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<PaginatedResponse<MaintenanceRequestModel>> getAssignedRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<PaginatedResponse<MaintenanceRequestModel>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<MaintenanceRequestModel> getMaintenanceRequestDetail(String id);
  Future<MaintenanceRequestModel> assignToWorkshop(
    String requestId,
    String workshopId,
  );
  Future<OrderModel> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  });
  Future<PaginatedResponse<OrderModel>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<OrderModel> assignToWorker(
    String orderId,
    String deliveryId,
    String workerId, {
    required String deliveryDate,
    required String deliveryTime,
  });
  Future<List<WorkshopModel>> getWorkshops();
  Future<List<DeliveryWorkerModel>> getDeliveryWorkers();
  Future<List<DeliveryWorkerModel>> getWorkers();
  Future<Map<String, dynamic>> getWorkerLocation(String workerId);
  Future<List<OrderModel>> getWorkerAssignments(String workerId);
}

class RegionalManagerRemoteDataSourceImpl
    implements RegionalManagerRemoteDataSource {
  final Dio dio;

  RegionalManagerRemoteDataSourceImpl(this.dio);

  @override
  Future<DashboardStatsModel> getDashboard() async {
    try {
      final response = await dio.get(ApiConstants.regionalManagerDashboard);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return DashboardStatsModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to fetch dashboard');
        }
      } else {
        throw ServerFailure(
          'Failed to fetch dashboard: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};
      if (status != null) queryParams['status'] = status;

      final response = await dio.get(
        ApiConstants.regionalManagerMaintenanceRequests,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> requests = data['data'];
          final requestsList =
              requests
                  .map((json) => MaintenanceRequestModel.fromJson(json))
                  .toList();

          // Parse pagination info from response - API docs show nested pagination object
          final paginationObj = data['pagination'] as Map<String, dynamic>?;
          final pagination =
              paginationObj != null
                  ? PaginationInfo(
                    currentPage: paginationObj['current_page'] ?? page,
                    lastPage: paginationObj['last_page'] ?? 1,
                    perPage: paginationObj['per_page'] ?? perPage,
                    total: paginationObj['total'] ?? requestsList.length,
                    from: paginationObj['from'],
                    to: paginationObj['to'],
                  )
                  : PaginationInfo(
                    currentPage: page,
                    lastPage: 1,
                    perPage: perPage,
                    total: requestsList.length,
                  );

          return PaginatedResponse(data: requestsList, pagination: pagination);
        } else {
          final pagination = PaginationInfo(
            currentPage: page,
            lastPage: 1,
            perPage: perPage,
            total: 0,
          );
          return PaginatedResponse(data: [], pagination: pagination);
        }
      } else {
        throw ServerFailure(
          'Failed to fetch requests: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<PaginatedResponse<MaintenanceRequestModel>> getAssignedRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};

      final response = await dio.get(
        ApiConstants.regionalManagerAssignedRequests,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> requests = data['data'];
          final requestsList =
              requests
                  .map((json) => MaintenanceRequestModel.fromJson(json))
                  .toList();

          // Parse pagination info from response - API docs show nested pagination object
          final paginationObj = data['pagination'] as Map<String, dynamic>?;
          final pagination =
              paginationObj != null
                  ? PaginationInfo(
                    currentPage: paginationObj['current_page'] ?? page,
                    lastPage: paginationObj['last_page'] ?? 1,
                    perPage: paginationObj['per_page'] ?? perPage,
                    total: paginationObj['total'] ?? requestsList.length,
                    from: paginationObj['from'],
                    to: paginationObj['to'],
                  )
                  : PaginationInfo(
                    currentPage: page,
                    lastPage: 1,
                    perPage: perPage,
                    total: requestsList.length,
                  );

          return PaginatedResponse(data: requestsList, pagination: pagination);
        } else {
          final pagination = PaginationInfo(
            currentPage: page,
            lastPage: 1,
            perPage: perPage,
            total: 0,
          );
          return PaginatedResponse(data: [], pagination: pagination);
        }
      } else {
        throw ServerFailure(
          'Failed to fetch assigned requests: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<PaginatedResponse<MaintenanceRequestModel>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      // API docs show done requests endpoint doesn't support pagination query params
      final response = await dio.get(ApiConstants.regionalManagerDoneRequests);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          // API docs show done requests returns data array and count (not pagination)
          final List<dynamic> requests =
              data['data'] is List ? data['data'] : [];
          final requestsList =
              requests
                  .map((json) => MaintenanceRequestModel.fromJson(json))
                  .toList();

          // Done endpoint returns count, not pagination
          final count = data['count'] as int? ?? requestsList.length;
          final pagination = PaginationInfo(
            currentPage: 1,
            lastPage: 1,
            perPage: count,
            total: count,
          );

          return PaginatedResponse(data: requestsList, pagination: pagination);
        } else {
          final pagination = PaginationInfo(
            currentPage: page,
            lastPage: 1,
            perPage: perPage,
            total: 0,
          );
          return PaginatedResponse(data: [], pagination: pagination);
        }
      } else {
        throw ServerFailure(
          'Failed to fetch done requests: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<MaintenanceRequestModel> getMaintenanceRequestDetail(String id) async {
    try {
      final response = await dio.get(
        ApiConstants.regionalManagerMaintenanceRequestDetail.replaceAll(
          '{id}',
          id,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to fetch request');
        }
      } else {
        throw ServerFailure(
          'Failed to fetch request: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<MaintenanceRequestModel> assignToWorkshop(
    String requestId,
    String workshopId,
  ) async {
    try {
      final response = await dio.post(
        ApiConstants.regionalManagerAssignToWorkshop.replaceAll(
          '{id}',
          requestId,
        ),
        data: {'workshop_id': workshopId},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(
            data['message'] ?? 'Failed to assign to workshop',
          );
        }
      } else {
        throw ServerFailure(
          'Failed to assign to workshop: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<OrderModel> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.regionalManagerCreateDelivery.replaceAll(
          '{id}',
          requestId,
        ),
        data: {
          'delivery_worker_id': deliveryWorkerId,
          'delivery_date': deliveryDate,
          'delivery_time': deliveryTime,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to create delivery');
        }
      } else {
        throw ServerFailure(
          'Failed to create delivery: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<PaginatedResponse<OrderModel>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};
      if (status != null) queryParams['status'] = status;

      final response = await dio.get(
        ApiConstants.regionalManagerDeliveryOrders,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> orders = data['data'];
          final ordersList =
              orders.map((json) => OrderModel.fromJson(json)).toList();

          // Parse pagination info from response
          final pagination = PaginationInfo(
            currentPage: data['current_page'] ?? page,
            lastPage: data['last_page'] ?? 1,
            perPage: data['per_page'] ?? perPage,
            total: data['total'] ?? ordersList.length,
            from: data['from'],
            to: data['to'],
          );

          return PaginatedResponse(data: ordersList, pagination: pagination);
        } else {
          final pagination = PaginationInfo(
            currentPage: page,
            lastPage: 1,
            perPage: perPage,
            total: 0,
          );
          return PaginatedResponse(data: [], pagination: pagination);
        }
      } else {
        throw ServerFailure(
          'Failed to fetch delivery orders: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<OrderModel> assignToWorker(
    String orderId,
    String deliveryId,
    String workerId, {
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    try {
      final requestData = <String, dynamic>{
        'order_id': orderId, // Include order_id in request body
        'delivery_id': deliveryId, // Include delivery_id in request body
        'delivery_worker_id': workerId, // Use delivery_worker_id instead of worker_id
        'delivery_date': deliveryDate,
        'delivery_time': deliveryTime,
      };

      final response = await dio.post(
        ApiConstants.regionalManagerAssignToWorker.replaceAll('{id}', orderId),
        data: requestData,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        } else {
          // Get detailed error message from API response
          final errorMessage =
              data['message'] ??
              (data['errors'] != null
                  ? data['errors'].toString()
                  : 'Failed to assign to worker');
          throw ServerFailure(errorMessage);
        }
      } else {
        throw ServerFailure(
          'Failed to assign to worker: ${response.statusMessage}',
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
      } else if (e.response != null) {
        // Extract error message from response
        final responseData = e.response?.data;
        final errorMessage =
            responseData is Map
                ? (responseData['message'] ??
                    (responseData['errors'] != null
                        ? responseData['errors'].toString()
                        : e.message))
                : e.message;
        throw ServerFailure(errorMessage ?? 'An error occurred');
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<WorkshopModel>> getWorkshops() async {
    try {
      final response = await dio.get(ApiConstants.regionalManagerWorkshops);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> workshops = data['data'];
          return workshops.map((json) => WorkshopModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch workshops: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<DeliveryWorkerModel>> getDeliveryWorkers() async {
    try {
      final response = await dio.get(
        ApiConstants.regionalManagerDeliveryWorkers,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> workers = data['data'];
          return workers
              .map((json) => DeliveryWorkerModel.fromJson(json))
              .toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch delivery workers: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<DeliveryWorkerModel>> getWorkers() async {
    try {
      final response = await dio.get(ApiConstants.regionalManagerWorkers);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> workers = data['data'];
          return workers
              .map((json) => DeliveryWorkerModel.fromJson(json))
              .toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch workers: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> getWorkerLocation(String workerId) async {
    try {
      final response = await dio.get(
        ApiConstants.regionalManagerWorkerLocation.replaceAll(
          '{workerId}',
          workerId,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return data['data'] as Map<String, dynamic>;
        } else {
          throw ServerFailure(
            data['message'] ?? 'Failed to fetch worker location',
          );
        }
      } else {
        throw ServerFailure(
          'Failed to fetch worker location: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<OrderModel>> getWorkerAssignments(String workerId) async {
    try {
      final response = await dio.get(
        ApiConstants.regionalManagerWorkerAssignments.replaceAll(
          '{workerId}',
          workerId,
        ),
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
          'Failed to fetch worker assignments: ${response.statusMessage}',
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
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
