import 'package:delivery_abn/data/models/dashboard_stats_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/general_distributor/general_distributor_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/order.dart';
// تأكد من مسار الـ import لهذه الملفات
import '../../widgets/status_badge.dart';
import '../maintenance_requests_page.dart';
import 'unassigned_requests_page.dart';
import 'done_requests_page.dart';
import 'delivery_orders_page.dart';
import '../delivery_worker/profile_page.dart';

class GeneralDistributorDashboardPage extends StatefulWidget {
  const GeneralDistributorDashboardPage({super.key});

  @override
  State<GeneralDistributorDashboardPage> createState() =>
      _GeneralDistributorDashboardPageState();
}

class _GeneralDistributorDashboardPageState
    extends State<GeneralDistributorDashboardPage> {
  // Local State Variables to preserve data across Bloc state changes
  DashboardStatsModel? _dashboardStats;
  List<MaintenanceRequest> _unassignedRequests = [];
  List<MaintenanceRequest> _doneRequests = [];
  List<Order> _deliveryOrders = [];

  bool _isLoadingInitial = true;
  bool _hasLoadedInitialData = false;
  int _retryCount = 0;
  static const int _maxRetries = 2;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted && !_hasLoadedInitialData) {
        context.read<GeneralDistributorBloc>().add(const LoadDashboardEvent());
      }
    });
  }

  void _loadSecondaryData() {
    if (!mounted) return;
    context.read<GeneralDistributorBloc>().add(
      const LoadUnassignedRequestsEvent(page: 1, perPage: 1000),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<GeneralDistributorBloc>().add(
          const LoadDoneRequestsEvent(page: 1, perPage: 1000),
        );
      }
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        context.read<GeneralDistributorBloc>().add(
          const LoadDeliveryOrdersEvent(page: 1, perPage: 1000),
        );
      }
    });
  }

  void _retryLoadData() {
    if (_retryCount < _maxRetries) {
      _retryCount++;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _loadInitialData();
        }
      });
    }
  }

  // هذه الدالة مسؤولة عن استخراج البيانات من الحالات المختلفة
  void _updateLocalState(GeneralDistributorState state) {
    bool shouldRebuild = false;

    // 1. Extract Stats
    if (state is DashboardLoaded) {
      _dashboardStats = state.stats;
      shouldRebuild = true;
    } else if (state is DashboardWithUnassignedRequestsLoaded) {
      _dashboardStats = state.stats;
      shouldRebuild = true;
    } else if (state is DashboardWithDoneRequestsLoaded) {
      _dashboardStats = state.stats;
      shouldRebuild = true;
    } else if (state is DashboardWithAllDataLoaded) {
      _dashboardStats = state.stats;
      shouldRebuild = true;
    }

    // 2. Extract Unassigned Requests
    if (state is UnassignedRequestsLoaded) {
      _unassignedRequests = state.requests;
      shouldRebuild = true;
    } else if (state is DashboardWithUnassignedRequestsLoaded) {
      _unassignedRequests = state.requests;
      shouldRebuild = true;
    } else if (state is DashboardWithAllDataLoaded) {
      _unassignedRequests = state.unassignedRequests;
      shouldRebuild = true;
    }

    // 3. Extract Done Requests
    if (state is DoneRequestsLoaded) {
      _doneRequests = state.requests;
      shouldRebuild = true;
    } else if (state is DashboardWithDoneRequestsLoaded) {
      _doneRequests = state.requests;
      shouldRebuild = true;
    } else if (state is DashboardWithAllDataLoaded) {
      _doneRequests = state.doneRequests;
      shouldRebuild = true;
    }

    // 4. Extract Delivery Orders
    if (state is DeliveryOrdersLoaded) {
      _deliveryOrders = state.orders;
      shouldRebuild = true;
    } else if (state is DashboardWithAllDataLoaded) {
      _deliveryOrders = state.deliveryOrders;
      shouldRebuild = true;
    }

    // إذا تم تحميل البيانات الأساسية، نوقف مؤشر التحميل الرئيسي
    if (_dashboardStats != null && _isLoadingInitial) {
      _isLoadingInitial = false;
      shouldRebuild = true;
    }

    if (shouldRebuild && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('General Distributor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications feature coming soon'),
                ),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          BlocListener<GeneralDistributorBloc, GeneralDistributorState>(
            listener: (context, state) {
              // نقوم بتحديث البيانات المحلية دائماً عند وصول أي حالة ناجحة
              _updateLocalState(state);

              if (state is GeneralDistributorError) {
                final errorMessage = state.message.toLowerCase();
                final isTimeout =
                    errorMessage.contains('timeout') ||
                    errorMessage.contains('connection');
                final is404 =
                    errorMessage.contains('404') ||
                    errorMessage.contains('not found');

                if ((isTimeout || is404) && _retryCount < _maxRetries) {
                  Future.delayed(const Duration(milliseconds: 1000), () {
                    if (mounted) _retryLoadData();
                  });
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: ${state.message}'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 4),
                  ),
                );
              } else if (state is DashboardLoaded) {
                // عند نجاح تحميل الداشبورد، نبدأ تحميل باقي البيانات
                if (!_hasLoadedInitialData) {
                  _hasLoadedInitialData = true;
                  _retryCount = 0;
                  _loadSecondaryData();
                }
              }
            },
            child: BlocBuilder<GeneralDistributorBloc, GeneralDistributorState>(
              builder: (context, state) {
                // إذا لم يتم تحميل الإحصائيات بعد، نظهر علامة التحميل
                if (_isLoadingInitial && _dashboardStats == null) {
                  if (state is GeneralDistributorError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red[300],
                            ),
                            const SizedBox(height: 16),
                            Text(state.message, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _isLoadingInitial = true;
                                });
                                context.read<GeneralDistributorBloc>().add(
                                  const LoadDashboardEvent(),
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                }

                // نستخدم البيانات المخزنة محلياً بدلاً من الاعتماد الكلي على الـ state الحالي
                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _isLoadingInitial = true;
                      _hasLoadedInitialData = false;
                    });
                    context.read<GeneralDistributorBloc>().add(
                      const LoadDashboardEvent(),
                    );
                    // سيتم استدعاء باقي البيانات تلقائياً عند نجاح الداشبورد
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_dashboardStats != null)
                          _buildStatsSection(context, _dashboardStats!),

                        const SizedBox(height: 24),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: _buildProcessFlowSection(context),
                        ),

                        const SizedBox(height: 24),
                        _buildUnassignedRequestsSection(context),

                        const SizedBox(height: 24),
                        _buildDoneRequestsSection(context),

                        const SizedBox(height: 24),
                        _buildDeliveryOrdersSection(context),

                        const SizedBox(height: 24),
                        Text(
                          'Quick Actions',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _buildActionChip(
                              context,
                              'All Requests',
                              Icons.description,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => const MaintenanceRequestsPage(
                                        role: 'general-distributor',
                                      ),
                                ),
                              ),
                            ),
                            _buildActionChip(
                              context,
                              'Unassigned',
                              Icons.assignment_late,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => const UnassignedRequestsPage(),
                                ),
                              ),
                            ),
                            _buildActionChip(
                              context,
                              'Done Requests',
                              Icons.check_circle,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DoneRequestsPage(),
                                ),
                              ),
                            ),
                            _buildActionChip(
                              context,
                              'Delivery Orders',
                              Icons.local_shipping,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DeliveryOrdersPage(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const MaintenanceRequestsPage(role: 'general-distributor'),
          const UnassignedRequestsPage(),
          const DoneRequestsPage(),
          const DeliveryOrdersPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_late),
            label: 'Unassigned',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Done',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Orders',
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets (بقيت كما هي مع تعديلات بسيطة لاستخدام المتغيرات المحلية) ---

  Widget _buildDrawer(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String userName = 'User';
        String userEmail = '';
        if (state is AuthAuthenticated) {
          userName = state.user.name;
          userEmail = state.user.email;
        }

        return Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(userName),
                accountEmail: Text(userEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Edit Profile'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.read<AuthBloc>().add(const LogoutEvent());
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsSection(BuildContext context, DashboardStatsModel stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(
              context,
              'Total Requests',
              (stats.totalRequests ?? 0).toString(),
              Icons.description,
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'Unassigned',
              (stats.unassignedRequests ?? 0).toString(),
              Icons.assignment_late,
              Colors.orange,
            ),
            _buildStatCard(
              context,
              'In Progress',
              (stats.processingRequests ?? 0).toString(),
              Icons.hourglass_empty,
              Colors.amber,
            ),
            _buildStatCard(
              context,
              'Done',
              (stats.doneRequests ?? 0).toString(),
              Icons.check_circle,
              Colors.green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      height: 350,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionChip(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Chip(
        avatar: Icon(icon, color: Colors.white),
        label: Text(label, style: const TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildProcessFlowSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Process Flow',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          width: 500,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildProcessStep(
                context,
                'Request',
                Icons.description,
                Colors.blue,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Assign City',
                Icons.location_city,
                Colors.orange,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Workshop',
                Icons.build,
                Colors.purple,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Done',
                Icons.check_circle,
                Colors.green,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProcessStep(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProcessArrow() {
    return Icon(Icons.arrow_forward, color: Colors.grey[400], size: 20);
  }

  Widget _buildUnassignedRequestsSection(BuildContext context) {
    // استخدام المتغير المحلي _unassignedRequests
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.assignment_late,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Unassigned Requests',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (_unassignedRequests.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_unassignedRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (_unassignedRequests.isNotEmpty)
              TextButton(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UnassignedRequestsPage(),
                      ),
                    ),
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_unassignedRequests.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: Colors.green,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'All requests assigned',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ..._unassignedRequests
              .take(5)
              .map((request) => _buildRequestCard(context, request)),
      ],
    );
  }

  Widget _buildDoneRequestsSection(BuildContext context) {
    // استخدام المتغير المحلي _doneRequests
    final requestsToShow = _doneRequests.where((r) => !r.hasDelivery).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Ready for Delivery',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (requestsToShow.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${requestsToShow.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (requestsToShow.isNotEmpty)
              TextButton(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DoneRequestsPage(),
                      ),
                    ),
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (requestsToShow.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No requests ready for delivery',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ...requestsToShow
              .take(5)
              .map((request) => _buildDoneRequestCard(context, request)),
      ],
    );
  }

  Widget _buildDeliveryOrdersSection(BuildContext context) {
    // استخدام المتغير المحلي _deliveryOrders
    final unassignedOrders =
        _deliveryOrders
            .where((o) => o.area == null || o.area!.isEmpty)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.local_shipping,
                    color: Colors.teal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Delivery Orders',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (unassignedOrders.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${unassignedOrders.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (_deliveryOrders.isNotEmpty)
              TextButton(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DeliveryOrdersPage(),
                      ),
                    ),
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_deliveryOrders.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No delivery orders',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ..._deliveryOrders
              .take(5)
              .map((order) => _buildOrderCard(context, order)),
      ],
    );
  }

  Widget _buildRequestCard(BuildContext context, MaintenanceRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_late,
                  color: Colors.orange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.requestNumber ??
                          'Request #${request.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (request.customerName != null &&
                        request.customerName!.isNotEmpty)
                      Text(
                        request.customerName!,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    if (request.address != null &&
                        request.address!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        request.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoneRequestCard(
    BuildContext context,
    MaintenanceRequest request,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.requestNumber ??
                          'Request #${request.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (request.customerName != null &&
                        request.customerName!.isNotEmpty)
                      Text(
                        request.customerName!,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    if (request.workshopName != null &&
                        request.workshopName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.build, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            request.workshopName!,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final needsAssignment = order.area == null || order.area!.isEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: needsAssignment ? 3 : 2,
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      needsAssignment
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  needsAssignment ? Icons.location_city : Icons.local_shipping,
                  color: needsAssignment ? Colors.orange : Colors.teal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (order.customerName.isNotEmpty)
                      Text(
                        order.customerName,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    if (order.area != null && order.area!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_city,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.area!,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (needsAssignment)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_city, color: Colors.orange, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Assign',
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
