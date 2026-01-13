import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/regional_manager/regional_manager_bloc.dart';
import '../../../domain/entities/maintenance_request.dart';
import 'maintenance_request_detail_page.dart';

class AssignedRequestsPage extends StatefulWidget {
  const AssignedRequestsPage({super.key});

  @override
  State<AssignedRequestsPage> createState() => _AssignedRequestsPageState();
}

class _AssignedRequestsPageState extends State<AssignedRequestsPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _hasMore = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadRequests();
    _scrollController.addListener(_onScroll);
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

  void _loadRequests({bool refresh = false}) {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    context.read<RegionalManagerBloc>().add(
          LoadAssignedRequestsEvent(
            page: _currentPage,
            perPage: 15,
          ),
        );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      if (_hasMore) {
        _currentPage++;
        _loadRequests();
      }
    }
  }

  Future<void> _refresh() async {
    _loadRequests(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Requests'),
      ),
      body: BlocConsumer<RegionalManagerBloc, RegionalManagerState>(
        listener: (context, state) {
          if (state is RegionalManagerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is RegionalManagerLoading && state is! AssignedRequestsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RegionalManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final requests = state is AssignedRequestsLoaded ? state.requests : <MaintenanceRequest>[];

          if (requests.isEmpty && state is! RegionalManagerLoading) {
            return const EmptyState(
              icon: Icons.assignment,
              title: 'No assigned requests',
              message: 'There are no assigned requests to display',
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: requests.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == requests.length) {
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
            ),
          );
        },
      ),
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
            const SizedBox(height: 8),
            StatusBadge(
              status: request.status.name,
              type: StatusType.maintenance,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MaintenanceRequestDetailPage(requestId: request.id),
            ),
          );
        },
      ),
    );
  }
}






