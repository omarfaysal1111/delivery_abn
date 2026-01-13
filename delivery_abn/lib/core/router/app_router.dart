import 'package:go_router/go_router.dart';
import '../../core/constants/user_roles.dart';
import '../../domain/entities/user.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/splash_page.dart';
import '../../presentation/pages/orders_page.dart';
import '../../presentation/pages/order_detail_page.dart';
import '../../presentation/pages/delivery_worker/delivery_worker_main_page.dart';
import '../../domain/entities/order.dart';

class AppRouter {
  static GoRouter createRouter(User? currentUser) {
    return GoRouter(
      initialLocation: currentUser != null ? _getHomeRoute(currentUser.role) : '/splash',
      redirect: (context, state) {
        final isLoggedIn = currentUser != null;
        final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/splash';

        if (!isLoggedIn && !isLoggingIn) {
          return '/login';
        }

        if (isLoggedIn && isLoggingIn) {
          return _getHomeRoute(currentUser!.role);
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        // Delivery Worker Routes
        GoRoute(
          path: '/delivery-worker/orders',
          builder: (context, state) => const DeliveryWorkerMainPage(),
        ),
        GoRoute(
          path: '/delivery-worker/orders/:id',
          builder: (context, state) {
            final order = state.extra as Order?;
            if (order != null) {
              return OrderDetailPage(order: order);
            }
            return const OrdersPage();
          },
        ),
        // Add more role-based routes here as we build them
      ],
    );
  }

  static String _getHomeRoute(UserRole role) {
    switch (role) {
      case UserRole.deliveryWorker:
        return '/delivery-worker/orders';
      case UserRole.adminManager:
        return '/admin-manager/dashboard';
      case UserRole.generalDistributor:
        return '/general-distributor/dashboard';
      case UserRole.regionalManager:
        return '/regional-manager/dashboard';
      case UserRole.workshopManager:
        return '/workshop-manager/dashboard';
    }
  }
}





