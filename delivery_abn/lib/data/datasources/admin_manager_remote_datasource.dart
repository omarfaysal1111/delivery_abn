import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/pagination_info.dart';
import '../../domain/entities/paginated_response.dart';
import '../models/maintenance_request_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/order_model.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';
import '../models/city_model.dart';
import '../models/workshop_model.dart';

abstract class AdminManagerRemoteDataSource {
  Future<DashboardStatsModel> getDashboard();
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    String? region,
    String? workshop,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  });
  Future<MaintenanceRequestModel> getMaintenanceRequestDetail(String id);
  Future<MaintenanceRequestModel> assignToCity(String requestId, String cityId);
  Future<PaginatedResponse<OrderModel>> getDeliveryOrders({
    String? status,
    String? deliveryStatus,
    int page = 1,
    int perPage = 15,
  });
  Future<PaginatedResponse<UserModel>> getUsers({
    String? role,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  });
  Future<List<CityModel>> getCities();
  Future<List<WorkshopModel>> getWorkshops();
}

class AdminManagerRemoteDataSourceImpl implements AdminManagerRemoteDataSource {
  final Dio dio;

  AdminManagerRemoteDataSourceImpl(this.dio);

  @override
  Future<DashboardStatsModel> getDashboard() async {
    try {
      final response = await dio.get(ApiConstants.adminDashboard);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return DashboardStatsModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to fetch dashboard');
        }
      } else {
        throw ServerFailure('Failed to fetch dashboard: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
    String? region,
    String? workshop,
    bool? unassigned,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null) queryParams['status'] = status;
      if (region != null) queryParams['region'] = region;
      if (workshop != null) queryParams['workshop'] = workshop;
      if (unassigned == true) queryParams['unassigned'] = '1';

      final response = await dio.get(
        ApiConstants.adminMaintenanceRequests,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> requests = data['data'];
          final requestsList = requests.map((json) => MaintenanceRequestModel.fromJson(json)).toList();
          
          // Parse pagination info from response - API docs show nested pagination object
          final paginationObj = data['pagination'] as Map<String, dynamic>?;
          final pagination = paginationObj != null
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
          
          return PaginatedResponse(
            data: requestsList,
            pagination: pagination,
          );
        } else {
          // Return empty paginated response
          final pagination = PaginationInfo(
            currentPage: page,
            lastPage: 1,
            perPage: perPage,
            total: 0,
          );
          return PaginatedResponse(data: [], pagination: pagination);
        }
      } else {
        throw ServerFailure('Failed to fetch requests: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
        ApiConstants.adminMaintenanceRequestDetail.replaceAll('{id}', id),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to fetch request');
        }
      } else {
        throw ServerFailure('Failed to fetch request: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
  Future<MaintenanceRequestModel> assignToCity(String requestId, String cityId) async {
    try {
      final response = await dio.post(
        ApiConstants.adminAssignToCity.replaceAll('{id}', requestId),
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
        throw ServerFailure('Failed to assign to city: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
    String? deliveryStatus,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null) queryParams['status'] = status;
      if (deliveryStatus != null) queryParams['delivery_status'] = deliveryStatus;

      final response = await dio.get(
        ApiConstants.adminDeliveryOrders,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> orders = data['data'];
          final ordersList = orders.map((json) => OrderModel.fromJson(json)).toList();
          
          // Parse pagination info from response - API docs show nested pagination object
          final paginationObj = data['pagination'] as Map<String, dynamic>?;
          final pagination = paginationObj != null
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
          
          return PaginatedResponse(
            data: ordersList,
            pagination: pagination,
          );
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
        throw ServerFailure('Failed to fetch orders: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
  Future<PaginatedResponse<UserModel>> getUsers({
    String? role,
    bool? isActive,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (role != null) queryParams['role'] = role;
      if (isActive != null) queryParams['is_active'] = isActive ? '1' : '0';

      final response = await dio.get(
        ApiConstants.adminUsers,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> users = data['data'];
          final usersList = users.map((json) => UserModel.fromJson({'user': json})).toList();
          
          // Parse pagination info from response
          final pagination = PaginationInfo(
            currentPage: data['current_page'] ?? page,
            lastPage: data['last_page'] ?? 1,
            perPage: data['per_page'] ?? perPage,
            total: data['total'] ?? usersList.length,
            from: data['from'],
            to: data['to'],
          );
          
          return PaginatedResponse(
            data: usersList,
            pagination: pagination,
          );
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
        throw ServerFailure('Failed to fetch users: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
      final response = await dio.get(ApiConstants.adminCities);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> cities = data['data'];
          return cities.map((json) => CityModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure('Failed to fetch cities: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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
  Future<List<WorkshopModel>> getWorkshops() async {
    try {
      final response = await dio.get(ApiConstants.adminWorkshops);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> workshops = data['data'];
          return workshops.map((json) => WorkshopModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure('Failed to fetch workshops: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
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

