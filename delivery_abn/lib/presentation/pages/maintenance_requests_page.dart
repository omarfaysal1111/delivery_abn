import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/status_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_retry.dart';
import '../../domain/entities/maintenance_request.dart';
import '../bloc/admin_manager/admin_manager_bloc.dart' as admin_bloc;
import '../bloc/general_distributor/general_distributor_bloc.dart' as gd_bloc;
import '../bloc/regional_manager/regional_manager_bloc.dart' as rm_bloc;
import '../bloc/workshop_manager/workshop_manager_bloc.dart' as wm_bloc;
import 'admin_manager/maintenance_request_detail_page.dart';
import 'general_distributor/maintenance_request_detail_page.dart' as gd;
import 'regional_manager/maintenance_request_detail_page.dart' as rm;
import 'workshop_manager/maintenance_request_detail_page.dart' as wm;

class MaintenanceRequestsPage extends StatefulWidget {
  final String role;
  final String? statusFilter;
  final String? regionFilter;
  final String? workshopFilter;
  final bool? unassignedOnly;

  const MaintenanceRequestsPage({
    super.key,
    required this.role,
    this.statusFilter,
    this.regionFilter,
    this.workshopFilter,
    this.unassignedOnly,
  });

  @override
  State<MaintenanceRequestsPage> createState() => _MaintenanceRequestsPageState();
}

class _MaintenanceRequestsPageState extends State<MaintenanceRequestsPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  Timer? _refreshTimer;
  bool _hasInitiatedLoad = false;

  @override
  void initState() {
    super.initState();
    // Load initial data
    _loadRequests();
    _scrollController.addListener(_onScroll);
    
    // Auto-refresh every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _refresh();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      // Check if we have more data to load from the current state
      final adminState = context.read<admin_bloc.AdminManagerBloc>().state;
      final gdState = context.read<gd_bloc.GeneralDistributorBloc>().state;
      final rmState = context.read<rm_bloc.RegionalManagerBloc>().state;
      final wmState = context.read<wm_bloc.WorkshopManagerBloc>().state;
      
      bool hasMore = false;
      if (widget.role == 'admin-manager' && adminState is admin_bloc.MaintenanceRequestsLoaded) {
        hasMore = adminState.hasMore;
      } else if (widget.role == 'general-distributor' && gdState is gd_bloc.MaintenanceRequestsLoaded) {
        hasMore = gdState.hasMore;
      } else if (widget.role == 'regional-manager' && rmState is rm_bloc.MaintenanceRequestsLoaded) {
        hasMore = rmState.hasMore;
      } else if (widget.role == 'workshop-manager' && wmState is wm_bloc.MaintenanceRequestsLoaded) {
        hasMore = wmState.hasMore;
      }
      
      if (hasMore) {
        _currentPage++;
        _loadRequests();
      }
    }
  }

  void _loadRequests({bool refresh = false}) {
    if (refresh) {
      _currentPage = 1;
      _hasInitiatedLoad = false;
    }

    if (widget.role == 'admin-manager') {
      context.read<admin_bloc.AdminManagerBloc>().add(
            admin_bloc.LoadMaintenanceRequestsEvent(
              status: widget.statusFilter,
              region: widget.regionFilter,
              workshop: widget.workshopFilter,
              unassigned: widget.unassignedOnly,
              page: _currentPage,
              perPage: 15,
            ),
          );
    } else if (widget.role == 'general-distributor') {
      if (!_hasInitiatedLoad || refresh) {
        _hasInitiatedLoad = true;
      }
      context.read<gd_bloc.GeneralDistributorBloc>().add(
            gd_bloc.LoadMaintenanceRequestsEvent(
              status: widget.statusFilter,
              unassigned: widget.unassignedOnly,
              page: _currentPage,
              perPage: 15,
            ),
          );
    } else if (widget.role == 'regional-manager') {
      context.read<rm_bloc.RegionalManagerBloc>().add(
            rm_bloc.LoadMaintenanceRequestsEvent(
              status: widget.statusFilter,
              page: _currentPage,
              perPage: 15,
            ),
          );
    } else if (widget.role == 'workshop-manager') {
      context.read<wm_bloc.WorkshopManagerBloc>().add(
            wm_bloc.LoadMaintenanceRequestsEvent(
              status: widget.statusFilter,
              page: _currentPage,
              perPage: 15,
            ),
          );
    }
  }

  Future<void> _refresh() async {
    _loadRequests(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Show filter dialog
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          if (widget.statusFilter != null || widget.regionFilter != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  if (widget.statusFilter != null)
                    Chip(
                      label: Text('Status: ${widget.statusFilter}'),
                      onDeleted: () {},
                    ),
                  if (widget.regionFilter != null)
                    Chip(
                      label: Text('Region: ${widget.regionFilter}'),
                      onDeleted: () {},
                    ),
                ],
              ),
            ),
          
          // Requests list
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _buildRequestsList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    if (widget.role == 'admin-manager') {
      return BlocBuilder<admin_bloc.AdminManagerBloc, admin_bloc.AdminManagerState>(
        builder: (context, state) {
          if (state is admin_bloc.AdminManagerLoading && state is! admin_bloc.MaintenanceRequestsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is admin_bloc.AdminManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final requests = state is admin_bloc.MaintenanceRequestsLoaded
              ? state.requests
              : <MaintenanceRequest>[];
          final hasMore = state is admin_bloc.MaintenanceRequestsLoaded
              ? state.hasMore
              : false;

          if (requests.isEmpty && state is! admin_bloc.AdminManagerLoading) {
            return const EmptyState(
              icon: Icons.description,
              title: 'No maintenance requests',
              message: 'There are no maintenance requests to display',
            );
          }

          return _buildRequestsListView(requests, hasMore);
        },
      );
    } else if (widget.role == 'workshop-manager') {
      return BlocBuilder<wm_bloc.WorkshopManagerBloc, wm_bloc.WorkshopManagerState>(
        builder: (context, state) {
          if (state is wm_bloc.WorkshopManagerLoading && state is! wm_bloc.MaintenanceRequestsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is wm_bloc.WorkshopManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final requests = state is wm_bloc.MaintenanceRequestsLoaded
              ? state.requests
              : <MaintenanceRequest>[];
          final hasMore = state is wm_bloc.MaintenanceRequestsLoaded
              ? state.hasMore
              : false;

          if (requests.isEmpty && state is! wm_bloc.WorkshopManagerLoading) {
            return const EmptyState(
              icon: Icons.description,
              title: 'No maintenance requests',
              message: 'There are no maintenance requests to display',
            );
          }

          return _buildRequestsListView(requests, hasMore);
        },
      );
    } else if (widget.role == 'general-distributor') {
      return BlocBuilder<gd_bloc.GeneralDistributorBloc, gd_bloc.GeneralDistributorState>(
        builder: (context, state) {
          // Show loading if state is loading or we've initiated load but don't have data yet
          final isLoading = state is gd_bloc.GeneralDistributorLoading ||
              (_hasInitiatedLoad && state is! gd_bloc.MaintenanceRequestsLoaded && 
               state is! gd_bloc.GeneralDistributorError);
          
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is gd_bloc.GeneralDistributorError) {
            _hasInitiatedLoad = false; // Reset on error
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          // Only extract requests if we have MaintenanceRequestsLoaded state
          if (state is gd_bloc.MaintenanceRequestsLoaded) {
            final requests = state.requests;
            final hasMore = state.hasMore;

            if (requests.isEmpty) {
              return const EmptyState(
                icon: Icons.description,
                title: 'No maintenance requests',
                message: 'There are no maintenance requests to display',
              );
            }

            return _buildRequestsListView(requests, hasMore);
          }

          // If we don't have MaintenanceRequestsLoaded yet, show loading
          return const Center(child: CircularProgressIndicator());
        },
      );
    } else if (widget.role == 'regional-manager') {
      return BlocBuilder<rm_bloc.RegionalManagerBloc, rm_bloc.RegionalManagerState>(
        builder: (context, state) {
          if (state is rm_bloc.RegionalManagerLoading && state is! rm_bloc.MaintenanceRequestsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is rm_bloc.RegionalManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final requests = state is rm_bloc.MaintenanceRequestsLoaded
              ? state.requests
              : <MaintenanceRequest>[];
          final hasMore = state is rm_bloc.MaintenanceRequestsLoaded
              ? state.hasMore
              : false;

          if (requests.isEmpty && state is! rm_bloc.RegionalManagerLoading) {
            return const EmptyState(
              icon: Icons.description,
              title: 'No maintenance requests',
              message: 'There are no maintenance requests to display',
            );
          }

          return _buildRequestsListView(requests, hasMore);
        },
      );
    }

    // For other roles, return empty for now
    return const EmptyState(
      icon: Icons.description,
      title: 'Not implemented',
      message: 'This view is not yet implemented for this role',
    );
  }

  Widget _buildRequestsListView(List<MaintenanceRequest> requests, bool hasMore) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: requests.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == requests.length) {
          // Load more indicator
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final request = requests[index];
        return _buildRequestCard(context, request);
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, MaintenanceRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          request.requestNumber ?? 'Request #${request.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (request.customerName != null) ...[
              const SizedBox(height: 4),
              Text('Customer: ${request.customerName}'),
            ],
            if (request.address != null) ...[
              const SizedBox(height: 4),
              Text(
                request.address!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (request.cityName != null || request.workshopName != null) ...[
              const SizedBox(height: 4),
              Text(
                [
                  if (request.cityName != null) request.cityName,
                  if (request.workshopName != null) request.workshopName,
                ].join(' • '),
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
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          if (widget.role == 'admin-manager') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MaintenanceRequestDetailPage(requestId: request.id),
              ),
            );
          } else if (widget.role == 'general-distributor') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => gd.MaintenanceRequestDetailPage(requestId: request.id),
              ),
            );
          } else if (widget.role == 'regional-manager') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => rm.MaintenanceRequestDetailPage(requestId: request.id),
              ),
            );
          } else if (widget.role == 'workshop-manager') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => wm.MaintenanceRequestDetailPage(requestId: request.id),
              ),
            );
          }
        },
      ),
    );
  }
}

