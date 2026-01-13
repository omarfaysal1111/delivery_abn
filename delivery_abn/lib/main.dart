import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/injection/injection_container.dart' as di;
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/orders/orders_bloc.dart';
import 'presentation/bloc/location/location_bloc.dart';
import 'presentation/bloc/camera/camera_bloc.dart';
import 'presentation/pages/splash_page.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/pages/delivery_worker/delivery_worker_main_page.dart';
import 'presentation/pages/admin_manager/dashboard_page.dart';
import 'presentation/pages/admin_manager/maintenance_request_detail_page.dart';
import 'presentation/pages/admin_manager/delivery_orders_page.dart' as admin;
import 'presentation/pages/admin_manager/users_page.dart';
import 'presentation/pages/admin_manager/cities_workshops_page.dart';
import 'presentation/pages/general_distributor/dashboard_page.dart';
import 'presentation/pages/general_distributor/unassigned_requests_page.dart';
import 'presentation/pages/general_distributor/done_requests_page.dart' as gd;
import 'presentation/pages/regional_manager/dashboard_page.dart' as rm_dash;
import 'presentation/pages/regional_manager/assigned_requests_page.dart';
import 'presentation/pages/regional_manager/done_requests_page.dart' as rm;
import 'presentation/pages/regional_manager/delivery_orders_page.dart'
    as rm_orders;
import 'presentation/pages/workshop_manager/dashboard_page.dart';
import 'presentation/pages/maintenance_requests_page.dart';
import 'presentation/bloc/admin_manager/admin_manager_bloc.dart';
import 'presentation/bloc/general_distributor/general_distributor_bloc.dart';
import 'presentation/bloc/regional_manager/regional_manager_bloc.dart';
import 'presentation/bloc/workshop_manager/workshop_manager_bloc.dart';
import 'core/constants/user_roles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await di.init();
    runApp(const MyApp());
  } catch (e, stackTrace) {
    debugPrint('Initialization error: $e');
    debugPrint('Stack trace: $stackTrace');

    // Run app anyway with error handling
    runApp(
      MaterialApp(
        title: 'Delivery App',
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Initialization Error',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Global navigator key for navigation from anywhere
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthBloc>()),
        BlocProvider(create: (_) => di.sl<OrdersBloc>()),
        BlocProvider(create: (_) => di.sl<LocationBloc>()),
        BlocProvider(create: (_) => di.sl<CameraBloc>()),
        BlocProvider(create: (_) => di.sl<AdminManagerBloc>()),
        BlocProvider(create: (_) => di.sl<GeneralDistributorBloc>()),
        BlocProvider(create: (_) => di.sl<RegionalManagerBloc>()),
        BlocProvider(create: (_) => di.sl<WorkshopManagerBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            // Reset all role-specific blocs to clear their state
            context.read<AdminManagerBloc>().reset();
            context.read<GeneralDistributorBloc>().reset();
            context.read<RegionalManagerBloc>().reset();
            context.read<WorkshopManagerBloc>().reset();
            
            // Navigate to splash page which will check auth and go to login
            // This ensures proper cleanup and prevents auto-login
            Future.microtask(() {
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                '/splash',
                (route) => false, // Remove all previous routes
              );
            });
          }
        },
        child: MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Delivery App',
          debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromRGBO(220, 53, 69, 0.8),
            brightness: Brightness.light,
            primary: const Color.fromRGBO(220, 53, 69, 0.8),
          ),
          useMaterial3: true,
          appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: const Color.fromRGBO(220, 53, 69, 0.8),
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: const Color.fromRGBO(220, 53, 69, 0.8),
                width: 2,
              ),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromRGBO(220, 53, 69, 0.8),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashPage(),
          '/login': (context) => const LoginPage(),
          // Delivery Worker routes
          '/delivery-worker/orders':
              (context) => const DeliveryWorkerMainPage(),
          // Admin Manager routes
          '/admin-manager/dashboard':
              (context) => const rm_dash.RegionalManagerDashboardPage(),
          '/admin-manager/maintenance-requests':
              (context) => const MaintenanceRequestsPage(role: 'admin-manager'),
          '/admin-manager/delivery-orders':
              (context) => const admin.DeliveryOrdersPage(),
          '/admin-manager/users': (context) => const UsersPage(),
          '/admin-manager/cities-workshops':
              (context) => const CitiesWorkshopsPage(),
          // General Distributor routes
          '/general-distributor/dashboard':
              (context) => const GeneralDistributorDashboardPage(),
          '/general-distributor/maintenance-requests':
              (context) =>
                  const MaintenanceRequestsPage(role: 'general-distributor'),
          '/general-distributor/unassigned-requests':
              (context) => const UnassignedRequestsPage(),
          '/general-distributor/done-requests':
              (context) => const gd.DoneRequestsPage(),
          // Regional Manager routes
          '/regional-manager/dashboard':
              (context) => const RegionalManagerDashboardPage(),
          '/regional-manager/maintenance-requests':
              (context) =>
                  const MaintenanceRequestsPage(role: 'regional-manager'),
          '/regional-manager/assigned-requests':
              (context) => const AssignedRequestsPage(),
          '/regional-manager/done-requests':
              (context) => const rm.DoneRequestsPage(),
          '/regional-manager/delivery-orders':
              (context) => const rm_orders.DeliveryOrdersPage(),
          // Workshop Manager routes
          '/workshop-manager/dashboard':
              (context) => const WorkshopManagerDashboardPage(),
          '/workshop-manager/maintenance-requests':
              (context) =>
                  const MaintenanceRequestsPage(role: 'workshop-manager'),
        },
        onGenerateRoute: (settings) {
          // Handle role-based navigation after login
          if (settings.name == '/home') {
            // This will be handled by auth bloc listener
            return MaterialPageRoute(builder: (_) => const SplashPage());
          }
          return null;
        },
        ),
      ),
    );
  }
}
