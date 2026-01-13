import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/pagination_info.dart';
import '../../domain/entities/paginated_response.dart';
import '../models/maintenance_request_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/order_model.dart';
import '../models/regional_manager_model.dart';
import '../models/city_model.dart';

abstract class GeneralDistributorRemoteDataSource {
  Future<DashboardStatsModel> getDashboard();
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  });
  Future<PaginatedResponse<MaintenanceRequestModel>> getUnassignedRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<MaintenanceRequestModel> getMaintenanceRequestDetail(String id);
  Future<MaintenanceRequestModel> assignToCity(String requestId, String cityId);
  Future<PaginatedResponse<MaintenanceRequestModel>> getDoneRequests({
    int page = 1,
    int perPage = 15,
  });
  Future<OrderModel> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  });
  Future<List<RegionalManagerModel>> getRegionalManagers();
  Future<List<CityModel>> getCities();
  Future<PaginatedResponse<OrderModel>> getDeliveryOrders({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<OrderModel> assignOrderToCity(String orderId, String cityId, String deliveryType);
}

class GeneralDistributorRemoteDataSourceImpl
    implements GeneralDistributorRemoteDataSource {
  final Dio dio;

  GeneralDistributorRemoteDataSourceImpl(this.dio);

  @override
  Future<DashboardStatsModel> getDashboard() async {
    try {
      final response = await dio.get(ApiConstants.generalDistributorDashboard);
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
      } else if (e.response?.statusCode == 404) {
        throw ServerFailure('API endpoint not found (404). Please try again.');
      } else {
        final errorMessage =
            e.response?.data?['message'] ?? e.message ?? 'An error occurred';
        throw ServerFailure('Failed to fetch dashboard: $errorMessage');
      }
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      // Build query parameters - only include pagination if perPage is reasonable
      final queryParams = <String, dynamic>{};

      // Only add pagination params if perPage is less than a large threshold
      if (perPage < 1000) {
        queryParams['page'] = page;
        queryParams['per_page'] = perPage;
      }

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (unassigned == true) {
        queryParams['unassigned'] = '1';
      }

      final response = await dio.get(
        ApiConstants.generalDistributorMaintenanceRequests,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Debug: Log response structure
        if (kDebugMode) {
          debugPrint('Maintenance requests response: ${data.toString()}');
        }

        if (data['success'] == true && data['data'] != null) {
          // Handle case where data might be a List or wrapped
          final dynamic dataValue = data['data'];
          final List<dynamic> requests =
              dataValue is List
                  ? dataValue
                  : (dataValue is Map && dataValue['data'] is List
                      ? dataValue['data']
                      : []);

          if (kDebugMode) {
            debugPrint('Parsed ${requests.length} requests from response');
          }

          // Parse requests with error handling
          final requestsList = <MaintenanceRequestModel>[];
          for (final json in requests) {
            try {
              if (json is Map<String, dynamic>) {
                requestsList.add(MaintenanceRequestModel.fromJson(json));
              }
            } catch (e) {
              // Log parsing error but continue with other items
              if (kDebugMode) {
                debugPrint('Error parsing maintenance request: $e');
                debugPrint('Request data: $json');
              }
            }
          }

          if (kDebugMode) {
            debugPrint(
              'Successfully parsed ${requestsList.length} maintenance requests',
            );
          }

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
          // Log why we're returning empty
          if (kDebugMode) {
            debugPrint('Response success is false or data is null');
            debugPrint('Response: ${data.toString()}');
          }

          // If success is false, throw an error with the message
          if (data['success'] == false) {
            throw ServerFailure(
              data['message'] ?? 'Failed to fetch maintenance requests',
            );
          }

          // If data is null but success is true, return empty list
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
  Future<PaginatedResponse<MaintenanceRequestModel>> getUnassignedRequests({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      // Use the dedicated unassigned requests endpoint
      // API docs show this endpoint doesn't support pagination query params
      final response = await dio.get(
        ApiConstants.generalDistributorUnassignedRequests,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          // API docs show unassigned returns data array and count (not pagination)
          final List<dynamic> requests =
              data['data'] is List ? data['data'] : [];
          final requestsList =
              requests
                  .map((json) => MaintenanceRequestModel.fromJson(json))
                  .toList();

          // Unassigned endpoint returns count, not pagination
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
          'Failed to fetch unassigned requests: ${response.statusMessage}',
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
        ApiConstants.generalDistributorMaintenanceRequestDetail.replaceAll(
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
  Future<MaintenanceRequestModel> assignToCity(
    String requestId,
    String cityId,
  ) async {
    try {
      final response = await dio.post(
        ApiConstants.generalDistributorAssignToCity.replaceAll(
          '{id}',
          requestId,
        ),
        data: {'city_id': cityId},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to assign to city');
        }
      } else {
        throw ServerFailure(
          'Failed to assign to city: ${response.statusMessage}',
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
      // Use the dedicated done requests endpoint
      // API docs show this endpoint doesn't support pagination query params
      final response = await dio.get(
        ApiConstants.generalDistributorDoneRequests,
      );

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
  Future<OrderModel> createDelivery({
    required String requestId,
    required String deliveryWorkerId,
    required String deliveryDate,
    required String deliveryTime,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.generalDistributorCreateDelivery.replaceAll(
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
  Future<List<RegionalManagerModel>> getRegionalManagers() async {
    try {
      final response = await dio.get(
        ApiConstants.generalDistributorRegionalManagers,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> managers = data['data'];
          return managers
              .map((json) => RegionalManagerModel.fromJson(json))
              .toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch regional managers: ${response.statusMessage}',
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
  Future<List<CityModel>> getCities() async {
    try {
      final response = await dio.get(ApiConstants.generalDistributorCities);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> cities = data['data'];
          return cities.map((json) => CityModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure(
          'Failed to fetch cities: ${response.statusMessage}',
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
      // Build query parameters - only include pagination if perPage is reasonable
      // Some APIs might not support pagination, so we make it optional
      final queryParams = <String, dynamic>{};

      // Only add pagination params if perPage is less than a large threshold
      // This allows the dashboard to request all orders without pagination
      if (perPage < 100) {
        queryParams['page'] = page;
        queryParams['per_page'] = perPage;
      }

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final response = await dio.get(
        ApiConstants.generalDistributorDeliveryOrders,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> orders = data['data'];
          final ordersList =
              orders.map((json) => OrderModel.fromJson(json)).toList();

          // Parse pagination info from response - API docs show nested pagination object
          final paginationObj = data['pagination'] as Map<String, dynamic>?;
          final pagination =
              paginationObj != null
                  ? PaginationInfo(
                    currentPage: paginationObj['current_page'] ?? page,
                    lastPage: paginationObj['last_page'] ?? 1,
                    perPage: paginationObj['per_page'] ?? perPage,
                    total: paginationObj['total'] ?? ordersList.length,
                    from: paginationObj['from'],
                    to: paginationObj['to'],
                  )
                  : PaginationInfo(
                    currentPage: page,
                    lastPage: 1,
                    perPage: perPage,
                    total: ordersList.length,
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
      } else if (e.response?.statusCode == 404) {
        // If 404, try without pagination parameters
        if (perPage < 1000) {
          try {
            final queryParams = <String, dynamic>{};
            if (status != null && status.isNotEmpty) {
              queryParams['status'] = status;
            }
            final retryResponse = await dio.get(
              ApiConstants.generalDistributorDeliveryOrders,
              queryParameters: queryParams.isNotEmpty ? queryParams : null,
            );
            if (retryResponse.statusCode == 200) {
              final data = retryResponse.data;
              if (data['success'] == true && data['data'] != null) {
                final List<dynamic> orders = data['data'];
                final ordersList =
                    orders.map((json) => OrderModel.fromJson(json)).toList();
                final pagination = PaginationInfo(
                  currentPage: 1,
                  lastPage: 1,
                  perPage: ordersList.length,
                  total: ordersList.length,
                );
                return PaginatedResponse(
                  data: ordersList,
                  pagination: pagination,
                );
              }
            }
          } catch (_) {
            // Fall through to throw original error
          }
        }
        throw ServerFailure(
          'API endpoint not found (404). Pagination may not be supported.',
        );
      } else {
        throw ServerFailure(e.message ?? 'An error occurred');
      }
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<OrderModel> assignOrderToCity(String orderId, String cityId, String deliveryType) async {
    try {
      final response = await dio.post(
        ApiConstants.generalDistributorAssignOrderToCity.replaceAll(
          '{id}',
          orderId,
        ),
        data: {
          'city_id': cityId,
          'delivery_type': deliveryType, // 'delivery_only' or 'delivery_and_installation'
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        } else {
          throw ServerFailure(
            data['message'] ?? 'Failed to assign order to city',
          );
        }
      } else {
        throw ServerFailure(
          'Failed to assign order to city: ${response.statusMessage}',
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
