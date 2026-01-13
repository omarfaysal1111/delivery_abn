import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/workshop_manager/workshop_manager_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../widgets/status_badge.dart';
import '../maintenance_requests_page.dart';
import 'maintenance_request_detail_page.dart';
import '../delivery_worker/profile_page.dart';

class WorkshopManagerDashboardPage extends StatefulWidget {
  const WorkshopManagerDashboardPage({super.key});

  @override
  State<WorkshopManagerDashboardPage> createState() =>
      _WorkshopManagerDashboardPageState();
}

class _WorkshopManagerDashboardPageState
    extends State<WorkshopManagerDashboardPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<WorkshopManagerBloc>().add(const LoadDashboardEvent());
    // Load maintenance requests
    context.read<WorkshopManagerBloc>().add(
      const LoadMaintenanceRequestsEvent(
        status: 'processing',
        page: 1,
        perPage: 5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle(_currentIndex)),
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
          BlocBuilder<WorkshopManagerBloc, WorkshopManagerState>(
            builder: (context, state) {
              if (state is WorkshopManagerLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is WorkshopManagerError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<WorkshopManagerBloc>().add(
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
                  context.read<WorkshopManagerBloc>().add(
                    const LoadDashboardEvent(),
                  );
                  context.read<WorkshopManagerBloc>().add(
                    const LoadMaintenanceRequestsEvent(
                      status: 'processing',
                      page: 1,
                      perPage: 5,
                    ),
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

                      // Active Requests
                      _buildActiveRequestsSection(context, state),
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
                              // Switch to the requests tab
                              setState(() {
                                _currentIndex = 1;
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

          // --- Child 1: Requests Page ---
          const MaintenanceRequestsPage(role: 'workshop-manager'),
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
        ],
      ),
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
              (stats.totalRequests ?? 0).toString(),
              Icons.description,
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'Pending',
              (stats.pendingRequests ?? 0).toString(),
              Icons.pending,
              Colors.orange,
            ),
            _buildStatCard(
              context,
              'Processing',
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
              _buildProcessStep(context, 'Received', Icons.inbox, Colors.blue),
              _buildProcessArrow(),
              _buildProcessStep(
                context,
                'Processing',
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

  Widget _buildActiveRequestsSection(
    BuildContext context,
    WorkshopManagerState state,
  ) {
    final activeRequests =
        state is MaintenanceRequestsLoaded
            ? state.requests
                .where((r) => r.status == MaintenanceStatus.processing)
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
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.build,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Active Requests',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (activeRequests.isNotEmpty)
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
                      '${activeRequests.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (activeRequests.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Switch to Requests tab
                  setState(() {
                    _currentIndex = 1;
                  });
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (activeRequests.isEmpty)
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
                  Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'No active requests',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ...activeRequests
              .take(5)
              .map((request) => _buildRequestCard(context, request)),
      ],
    );
  }

  // --- ERROR WAS HERE ---
  // The MaintenanceRequestsPage was incorrectly pasted inside this function.
  // It has been cleaned to return only the Card Widget.
  Widget _buildRequestCard(BuildContext context, MaintenanceRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => MaintenanceRequestDetailPage(requestId: request.id),
            ),
          );
        },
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
                child: const Icon(Icons.build, color: Colors.orange, size: 24),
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
                    const SizedBox(height: 8),
                    StatusBadge(
                      status: request.status.name,
                      type: StatusType.maintenance,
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
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Update',
                          style: TextStyle(color: Colors.green, fontSize: 12),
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

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'Workshop Manager Dashboard';
      case 1:
        return 'Maintenance Requests';
      default:
        return 'Workshop Manager Dashboard';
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
}
