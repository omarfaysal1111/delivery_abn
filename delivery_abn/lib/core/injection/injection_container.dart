import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/datasources/location_datasource.dart';
import '../../data/datasources/camera_datasource.dart';
import '../../data/datasources/admin_manager_remote_datasource.dart';
import '../../data/datasources/general_distributor_remote_datasource.dart';
import '../../data/datasources/regional_manager_remote_datasource.dart';
import '../../data/datasources/workshop_manager_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/camera_repository_impl.dart';
import '../../data/repositories/admin_manager_repository_impl.dart';
import '../../data/repositories/general_distributor_repository_impl.dart';
import '../../data/repositories/regional_manager_repository_impl.dart';
import '../../data/repositories/workshop_manager_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../domain/repositories/admin_manager_repository.dart';
import '../../domain/repositories/general_distributor_repository.dart';
import '../../domain/repositories/regional_manager_repository.dart';
import '../../domain/repositories/workshop_manager_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/orders/get_orders_usecase.dart';
import '../../domain/usecases/orders/start_trip_usecase.dart';
import '../../domain/usecases/orders/confirm_arrival_usecase.dart';
import '../../domain/usecases/location/get_current_location_usecase.dart';
import '../../domain/usecases/camera/take_photo_usecase.dart';
import '../../domain/usecases/admin_manager/get_dashboard_stats_usecase.dart';
import '../../domain/usecases/admin_manager/get_maintenance_requests_usecase.dart';
import '../../domain/usecases/admin_manager/get_maintenance_request_detail_usecase.dart'
    as admin;
import '../../domain/usecases/admin_manager/assign_to_city_usecase.dart';
import '../../domain/usecases/admin_manager/get_delivery_orders_usecase.dart'
    as admin;
import '../../domain/usecases/admin_manager/get_users_usecase.dart';
import '../../domain/usecases/admin_manager/get_cities_usecase.dart';
import '../../domain/usecases/admin_manager/get_workshops_usecase.dart';
import '../../domain/usecases/general_distributor/get_dashboard_stats_usecase.dart'
    as gd;
import '../../domain/usecases/general_distributor/get_maintenance_requests_usecase.dart'
    as gd;
import '../../domain/usecases/general_distributor/get_unassigned_requests_usecase.dart';
import '../../domain/usecases/general_distributor/get_done_requests_usecase.dart';
import '../../domain/usecases/general_distributor/create_delivery_usecase.dart';
import '../../domain/usecases/general_distributor/get_regional_managers_usecase.dart';
import '../../domain/usecases/general_distributor/get_delivery_orders_usecase.dart'
    as gd_orders;
import '../../domain/usecases/general_distributor/assign_order_to_city_usecase.dart';
import '../../domain/usecases/regional_manager/get_dashboard_stats_usecase.dart'
    as rm;
import '../../domain/usecases/regional_manager/get_maintenance_requests_usecase.dart'
    as rm;
import '../../domain/usecases/regional_manager/get_assigned_requests_usecase.dart';
import '../../domain/usecases/regional_manager/get_done_requests_usecase.dart'
    as rm;
import '../../domain/usecases/regional_manager/get_maintenance_request_detail_usecase.dart'
    as rm_detail;
import '../../domain/usecases/regional_manager/assign_to_workshop_usecase.dart';
import '../../domain/usecases/regional_manager/create_delivery_usecase.dart'
    as rm;
import '../../domain/usecases/regional_manager/get_delivery_orders_usecase.dart'
    as rm_orders;
import '../../domain/usecases/regional_manager/assign_to_worker_usecase.dart';
import '../../domain/usecases/regional_manager/get_workshops_usecase.dart'
    as rm;
import '../../domain/usecases/regional_manager/get_delivery_workers_usecase.dart';
import '../../domain/usecases/workshop_manager/get_dashboard_stats_usecase.dart'
    as wm;
import '../../domain/usecases/workshop_manager/get_maintenance_requests_usecase.dart'
    as wm;
import '../../domain/usecases/workshop_manager/get_maintenance_request_detail_usecase.dart'
    as wm;
import '../../domain/usecases/workshop_manager/update_status_usecase.dart';
import '../../domain/usecases/workshop_manager/mark_done_usecase.dart';
import '../../domain/usecases/workshop_manager/get_comments_usecase.dart';
import '../../domain/usecases/workshop_manager/add_comment_usecase.dart';
import '../../presentation/bloc/auth/auth_bloc.dart';
import '../../presentation/bloc/orders/orders_bloc.dart';
import '../../presentation/bloc/location/location_bloc.dart';
import '../../presentation/bloc/camera/camera_bloc.dart';
import '../../presentation/bloc/admin_manager/admin_manager_bloc.dart';
import '../../presentation/bloc/general_distributor/general_distributor_bloc.dart';
import '../../presentation/bloc/regional_manager/regional_manager_bloc.dart';
import '../../presentation/bloc/workshop_manager/workshop_manager_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Data Sources - Register AuthLocalDataSource first (needed by Dio interceptor)
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );

  // Dio
  sl.registerLazySingleton(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {ApiConstants.contentType: ApiConstants.applicationJson},
      ),
    );

    // Add interceptors for token and error handling
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final token = await sl<AuthLocalDataSource>().getToken();
            if (token != null && token.isNotEmpty) {
              // Set authorization header properly
              options.headers[ApiConstants.authorization] =
                  '${ApiConstants.bearer} $token';
            }
          } catch (e) {
            // If token retrieval fails, continue without token
            // This prevents the interceptor from blocking requests
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Handle 401/403 errors - token invalid or expired
          if (error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            try {
              // Clear token and user data
              await sl<AuthLocalDataSource>().clearUser();
            } catch (e) {
              // Ignore errors during cleanup
            }
          }
          handler.next(error);
        },
      ),
    );

    return dio;
  });

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AdminManagerRemoteDataSource>(
    () => AdminManagerRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<GeneralDistributorRemoteDataSource>(
    () => GeneralDistributorRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RegionalManagerRemoteDataSource>(
    () => RegionalManagerRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<WorkshopManagerRemoteDataSource>(
    () => WorkshopManagerRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<LocationDataSource>(() => LocationDataSourceImpl());
  sl.registerLazySingleton<CameraDataSource>(() => CameraDataSourceImpl());

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<CameraRepository>(
    () => CameraRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton<AdminManagerRepository>(
    () => AdminManagerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<GeneralDistributorRepository>(
    () => GeneralDistributorRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<RegionalManagerRepository>(
    () => RegionalManagerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<WorkshopManagerRepository>(
    () => WorkshopManagerRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => GetOrdersUseCase(sl()));
  sl.registerLazySingleton(() => StartTripUseCase(sl()));
  sl.registerLazySingleton(() => ConfirmArrivalUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentLocationUseCase(sl()));
  sl.registerLazySingleton(() => TakePhotoUseCase(sl()));
  sl.registerLazySingleton(() => GetDashboardStatsUseCase(sl()));
  sl.registerLazySingleton(() => GetMaintenanceRequestsUseCase(sl()));
  sl.registerLazySingleton(
    () => admin.GetMaintenanceRequestDetailUseCase(sl()),
  );
  sl.registerLazySingleton(() => AssignToCityUseCase(sl()));
  sl.registerLazySingleton(() => admin.GetDeliveryOrdersUseCase(sl()));
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => GetCitiesUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkshopsUseCase(sl()));
  // General Distributor use cases (using aliased imports to avoid conflicts)
  sl.registerLazySingleton(() => gd.GetDashboardStatsUseCase(sl()));
  sl.registerLazySingleton(() => gd.GetMaintenanceRequestsUseCase(sl()));
  sl.registerLazySingleton(() => GetUnassignedRequestsUseCase(sl()));
  sl.registerLazySingleton(() => GetDoneRequestsUseCase(sl()));
  sl.registerLazySingleton(() => CreateDeliveryUseCase(sl()));
  sl.registerLazySingleton(() => GetRegionalManagersUseCase(sl()));
  sl.registerLazySingleton(() => gd_orders.GetDeliveryOrdersUseCase(sl()));
  sl.registerLazySingleton(() => AssignOrderToCityUseCase(sl()));
  // Regional Manager use cases
  sl.registerLazySingleton(() => rm.GetDashboardStatsUseCase(sl()));
  sl.registerLazySingleton(() => rm.GetMaintenanceRequestsUseCase(sl()));
  sl.registerLazySingleton(() => GetAssignedRequestsUseCase(sl()));
  sl.registerLazySingleton(() => rm.GetDoneRequestsUseCase(sl()));
  sl.registerLazySingleton(
    () => rm_detail.GetMaintenanceRequestDetailUseCase(sl()),
  );
  sl.registerLazySingleton(() => AssignToWorkshopUseCase(sl()));
  sl.registerLazySingleton(() => rm.CreateDeliveryUseCase(sl()));
  sl.registerLazySingleton(() => rm_orders.GetDeliveryOrdersUseCase(sl()));
  sl.registerLazySingleton(() => AssignToWorkerUseCase(sl()));
  sl.registerLazySingleton(() => rm.GetWorkshopsUseCase(sl()));
  sl.registerLazySingleton(() => GetDeliveryWorkersUseCase(sl()));
  // Workshop Manager use cases
  sl.registerLazySingleton(() => wm.GetDashboardStatsUseCase(sl()));
  sl.registerLazySingleton(() => wm.GetMaintenanceRequestsUseCase(sl()));
  sl.registerLazySingleton(() => wm.GetMaintenanceRequestDetailUseCase(sl()));
  sl.registerLazySingleton(() => UpdateStatusUseCase(sl()));
  sl.registerLazySingleton(() => MarkDoneUseCase(sl()));
  sl.registerLazySingleton(() => GetCommentsUseCase(sl()));
  sl.registerLazySingleton(() => AddCommentUseCase(sl()));

  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => OrdersBloc(
      getOrdersUseCase: sl(),
      startTripUseCase: sl(),
      confirmArrivalUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => LocationBloc(
      getCurrentLocationUseCase: sl(),
      locationRepository: sl(),
      orderRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => CameraBloc(takePhotoUseCase: sl(), cameraRepository: sl()),
  );
  sl.registerFactory(
    () => AdminManagerBloc(
      getDashboardStatsUseCase: sl(),
      getMaintenanceRequestsUseCase: sl(),
      getMaintenanceRequestDetailUseCase:
          sl<admin.GetMaintenanceRequestDetailUseCase>(),
      assignToCityUseCase: sl(),
      getDeliveryOrdersUseCase: sl<admin.GetDeliveryOrdersUseCase>(),
      getUsersUseCase: sl(),
      getCitiesUseCase: sl(),
      getWorkshopsUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => GeneralDistributorBloc(
      getDashboardStatsUseCase: sl<gd.GetDashboardStatsUseCase>(),
      getMaintenanceRequestsUseCase: sl<gd.GetMaintenanceRequestsUseCase>(),
      getUnassignedRequestsUseCase: sl(),
      getDoneRequestsUseCase: sl(),
      getMaintenanceRequestDetailUseCase:
          sl<admin.GetMaintenanceRequestDetailUseCase>(),
      assignToCityUseCase: sl(),
      createDeliveryUseCase: sl(),
      getRegionalManagersUseCase: sl(),
      getCitiesUseCase: sl(),
      getDeliveryOrdersUseCase: sl<gd_orders.GetDeliveryOrdersUseCase>(),
      assignOrderToCityUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => RegionalManagerBloc(
      getDashboardStatsUseCase: sl<rm.GetDashboardStatsUseCase>(),
      getMaintenanceRequestsUseCase: sl<rm.GetMaintenanceRequestsUseCase>(),
      getAssignedRequestsUseCase: sl(),
      getDoneRequestsUseCase: sl<rm.GetDoneRequestsUseCase>(),
      getMaintenanceRequestDetailUseCase:
          sl<rm_detail.GetMaintenanceRequestDetailUseCase>(),
      assignToWorkshopUseCase: sl(),
      createDeliveryUseCase: sl<rm.CreateDeliveryUseCase>(),
      getDeliveryOrdersUseCase: sl<rm_orders.GetDeliveryOrdersUseCase>(),
      assignToWorkerUseCase: sl(),
      getWorkshopsUseCase: sl<rm.GetWorkshopsUseCase>(),
      getDeliveryWorkersUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => WorkshopManagerBloc(
      getDashboardStatsUseCase: sl<wm.GetDashboardStatsUseCase>(),
      getMaintenanceRequestsUseCase: sl<wm.GetMaintenanceRequestsUseCase>(),
      getMaintenanceRequestDetailUseCase:
          sl<wm.GetMaintenanceRequestDetailUseCase>(),
      updateStatusUseCase: sl(),
      markDoneUseCase: sl(),
      getCommentsUseCase: sl(),
      addCommentUseCase: sl(),
    ),
  );
}
