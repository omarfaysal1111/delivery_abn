import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/regional_manager/regional_manager_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/order.dart';
import '../../widgets/status_badge.dart';
import '../maintenance_requests_page.dart';
import 'assigned_requests_page.dart';
import 'done_requests_page.dart';
import 'delivery_orders_page.dart';
import '../order_detail_page.dart';
import '../delivery_worker/profile_page.dart';

class RegionalManagerDashboardPage extends StatefulWidget {
  const RegionalManagerDashboardPage({super.key});

  @override
  State<RegionalManagerDashboardPage> createState() =>
      _RegionalManagerDashboardPageState();
}

class _RegionalManagerDashboardPageState
    extends State<RegionalManagerDashboardPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<RegionalManagerBloc>().add(const LoadDashboardEvent());
    // Load assigned requests
    context.read<RegionalManagerBloc>().add(
      const LoadAssignedRequestsEvent(page: 1, perPage: 5),
    );
    // Load done requests
    context.read<RegionalManagerBloc>().add(
      const LoadDoneRequestsEvent(page: 1, perPage: 5),
    );
    // Load delivery orders (we'll filter ongoing in UI)
    context.read<RegionalManagerBloc>().add(
      const LoadDeliveryOrdersEvent(page: 1, perPage: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("_getAppBarTitle(_currentIndex)"),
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
          // --- Child 0: Dashboard ---
          BlocBuilder<RegionalManagerBloc, RegionalManagerState>(
            builder: (context, state) {
              if (state is RegionalManagerLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is RegionalManagerError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<RegionalManagerBloc>().add(
                            const LoadDashboardEvent(),
                          );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final stats = state is DashboardLoaded ? state.stats : null;

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<RegionalManagerBloc>().add(
                    const LoadDashboardEvent(),
                  );
                  context.read<RegionalManagerBloc>().add(
                    const LoadAssignedRequestsEvent(page: 1, perPage: 5),
                  );
                  context.read<RegionalManagerBloc>().add(
                    const LoadDoneRequestsEvent(page: 1, perPage: 5),
                  );
                  context.read<RegionalManagerBloc>().add(
                    const LoadDeliveryOrdersEvent(page: 1, perPage: 10),
                  );
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats Cards
                      if (stats != null) _buildStatsSection(context, stats),
                      const SizedBox(height: 24),

                      // Process Flow
                      _buildProcessFlowSection(context),
                      const SizedBox(height: 24),

                      // Assigned Requests (Need Workshop Assignment)
                      _buildAssignedRequestsSection(context, state),
                      const SizedBox(height: 24),

                      // Done Requests (Ready for Delivery)
                      _buildDoneRequestsSection(context, state),
                      const SizedBox(height: 24),

                      // Ongoing Deliveries (Need Worker Assignment)
                      _buildOngoingDeliveriesSection(context, state),
                      const SizedBox(height: 24),

                      // Quick Actions
                      Text(
                        'Quick Actions',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => const MaintenanceRequestsPage(
                                        role: 'regional-manager',
                                      ),
                                ),
                              );
                            },
                          ),
                          _buildActionChip(
                            context,
                            'Assigned',
                            Icons.assignment,
                            () {
                              // Switch to Assigned Tab
                              setState(() {
                                _currentIndex = 1;
                              });
                            },
                          ),
                          _buildActionChip(
                            context,
                            'Done Requests',
                            Icons.check_circle,
                            () {
                              // Switch to Done Tab
                              setState(() {
                                _currentIndex = 2;
                              });
                            },
                          ),
                          _buildActionChip(
                            context,
                            'Delivery Orders',
                            Icons.local_shipping,
                            () {
                              // Switch to Orders Tab
                              setState(() {
                                _currentIndex = 3;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // --- Child 1: Assigned Requests ---
          const AssignedRequestsPage(),
          // --- Child 2: Done Requests ---
          const DoneRequestsPage(),
          // --- Child 3: Delivery Orders ---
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
            icon: Icon(Icons.assignment),
            label: 'Assigned',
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

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'Regional Manager Dashboard';
      case 1:
        return 'Assigned Requests';
      case 2:
        return 'Done Requests';
      case 3:
        return 'Delivery Orders';
      default:
        return 'Regional Manager Dashboard';
    }
  }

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
                leading: const Icon(Icons.data_usage),
                title: const Text('View Data'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('View Data feature coming soon'),
                    ),
                  );
                },
              ),
              const Divider(),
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

  Widget _buildStatsSection(BuildContext context, DashboardStats stats) {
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
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              context,
              'Total Requests',
              stats.totalRequests.toString(),
              Icons.description,
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'Assigned',
              (stats.processingRequests ?? 0).toString(),
              Icons.assignment,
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
              stats.doneRequests.toString(),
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
    return Card(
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
                'Assigned',
                Icons.assignment,
                Colors.blue,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Assign Workshop',
                Icons.build,
                Colors.orange,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Done',
                Icons.check_circle,
                Colors.green,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Create Delivery',
                Icons.local_shipping,
                Colors.teal,
              ),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Assign Worker',
                Icons.person,
                Colors.purple,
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
    return Flexible(
      child: Column(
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
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProcessArrow() {
    return Icon(Icons.arrow_forward, color: Colors.grey[400], size: 16);
  }

  Widget _buildAssignedRequestsSection(
    BuildContext context,
    RegionalManagerState state,
  ) {
    final assignedRequests =
        state is AssignedRequestsLoaded
            ? state.requests
                .where((r) => r.workshopId == null || r.workshopId!.isEmpty)
                .toList()
            : <MaintenanceRequest>[];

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
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.assignment,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Need Workshop Assignment',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (assignedRequests.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${assignedRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (assignedRequests.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Switch to Assigned Tab
                  setState(() {
                    _currentIndex = 1;
                  });
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (assignedRequests.isEmpty)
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
                    'All requests assigned to workshops',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ...assignedRequests
              .take(5)
              .map((request) => _buildRequestCard(context, request)),
      ],
    );
  }

  Widget _buildDoneRequestsSection(
    BuildContext context,
    RegionalManagerState state,
  ) {
    final doneRequests =
        state is DoneRequestsLoaded
            ? state.requests.where((r) => !r.hasDelivery).toList()
            : <MaintenanceRequest>[];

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
                if (doneRequests.isNotEmpty)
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
                      '${doneRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (doneRequests.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Switch to Done Tab
                  setState(() {
                    _currentIndex = 2;
                  });
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (doneRequests.isEmpty)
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
          ...doneRequests
              .take(5)
              .map((request) => _buildDoneRequestCard(context, request)),
      ],
    );
  }

  Widget _buildOngoingDeliveriesSection(
    BuildContext context,
    RegionalManagerState state,
  ) {
    final orders =
        state is DeliveryOrdersLoaded
            ? state.orders
                .where(
                  (o) =>
                      o.deliveryStatus == OrderStatus.received ||
                      o.deliveryStatus == OrderStatus.shipped,
                )
                .toList()
            : <Order>[];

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
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.local_shipping,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Ongoing Deliveries',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (orders.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${orders.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (orders.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Switch to Orders Tab
                  setState(() {
                    _currentIndex = 3;
                  });
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (orders.isEmpty)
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
                    'No ongoing deliveries',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ...orders.take(5).map((order) => _buildDeliveryCard(context, order)),
      ],
    );
  }

  Widget _buildRequestCard(BuildContext context, MaintenanceRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to detail page
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment,
                  color: Colors.blue,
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
                    if (request.cityName != null &&
                        request.cityName!.isNotEmpty) ...[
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
                            request.cityName!,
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

  Widget _buildDoneRequestCard(
    BuildContext context,
    MaintenanceRequest request,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navigate to detail page to create delivery
        },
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
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_shipping,
                          color: Colors.teal,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Create',
                          style: TextStyle(color: Colors.teal, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- ERROR WAS HERE ---
  // The structure was mixed with the IndexedStack children.
  // This method now correctly returns only the Card widget.
  Widget _buildDeliveryCard(BuildContext context, Order order) {
    final statusColor =
        order.deliveryStatus == OrderStatus.received
            ? Colors.orange
            : Colors.blue;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.local_shipping, color: statusColor, size: 24),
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
                    const SizedBox(height: 8),
                    StatusBadge(
                      status: order.deliveryStatus.name,
                      type: StatusType.delivery,
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person, color: Colors.purple, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Assign',
                          style: TextStyle(color: Colors.purple, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
