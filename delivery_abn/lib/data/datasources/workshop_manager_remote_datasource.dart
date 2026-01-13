import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/pagination_info.dart';
import '../../domain/entities/paginated_response.dart';
import '../models/maintenance_request_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/comment_model.dart';

abstract class WorkshopManagerRemoteDataSource {
  Future<DashboardStatsModel> getDashboard();
  Future<PaginatedResponse<MaintenanceRequestModel>> getMaintenanceRequests({
    String? status,
    int page = 1,
    int perPage = 15,
  });
  Future<MaintenanceRequestModel> getMaintenanceRequestDetail(String id);
  Future<MaintenanceRequestModel> updateStatus(String requestId, String status);
  Future<MaintenanceRequestModel> markDone(String requestId);
  Future<List<CommentModel>> getComments(String requestId);
  Future<CommentModel> addComment(String requestId, String comment);
}

class WorkshopManagerRemoteDataSourceImpl implements WorkshopManagerRemoteDataSource {
  final Dio dio;

  WorkshopManagerRemoteDataSourceImpl(this.dio);

  @override
  Future<DashboardStatsModel> getDashboard() async {
    try {
      final response = await dio.get(ApiConstants.workshopManagerDashboard);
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
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null) queryParams['status'] = status;

      final response = await dio.get(
        ApiConstants.workshopManagerMaintenanceRequests,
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
        ApiConstants.workshopManagerMaintenanceRequestDetail.replaceAll('{id}', id),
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
  Future<MaintenanceRequestModel> updateStatus(String requestId, String status) async {
    try {
      final response = await dio.put(
        ApiConstants.workshopManagerUpdateStatus.replaceAll('{id}', requestId),
        data: {'status': status},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to update status');
        }
      } else {
        throw ServerFailure('Failed to update status: ${response.statusMessage}');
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
  Future<MaintenanceRequestModel> markDone(String requestId) async {
    try {
      final response = await dio.post(
        ApiConstants.workshopManagerMarkDone.replaceAll('{id}', requestId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return MaintenanceRequestModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to mark as done');
        }
      } else {
        throw ServerFailure('Failed to mark as done: ${response.statusMessage}');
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
  Future<List<CommentModel>> getComments(String requestId) async {
    try {
      final response = await dio.get(
        ApiConstants.workshopManagerComments.replaceAll('{id}', requestId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> comments = data['data'];
          return comments.map((json) => CommentModel.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw ServerFailure('Failed to fetch comments: ${response.statusMessage}');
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
  Future<CommentModel> addComment(String requestId, String comment) async {
    try {
      final response = await dio.post(
        ApiConstants.workshopManagerAddComment.replaceAll('{id}', requestId),
        data: {'comment': comment},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return CommentModel.fromJson(data['data']);
        } else {
          throw ServerFailure(data['message'] ?? 'Failed to add comment');
        }
      } else {
        throw ServerFailure('Failed to add comment: ${response.statusMessage}');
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

