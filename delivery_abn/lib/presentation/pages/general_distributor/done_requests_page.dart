import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/general_distributor/general_distributor_bloc.dart';
import '../../../domain/entities/maintenance_request.dart';
import 'maintenance_request_detail_page.dart';

class DoneRequestsPage extends StatefulWidget {
  const DoneRequestsPage({super.key});

  @override
  State<DoneRequestsPage> createState() => _DoneRequestsPageState();
}

class _DoneRequestsPageState extends State<DoneRequestsPage> {
  final ScrollController _scrollController = ScrollController();

  // Local state to persist data to prevent UI flashing
  List<MaintenanceRequest> _currentRequests = [];

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadRequests({bool refresh = false}) {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _isLoadingMore = false;
      // Optional: Clear list on manual refresh if you want to show a clear loading state
      // _currentRequests.clear();
    }

    if (_isLoadingMore && !refresh) return;

    if (!refresh && _currentPage > 1) {
      _isLoadingMore = true;
      setState(() {}); // Update UI to show bottom loader
    }

    context.read<GeneralDistributorBloc>().add(
      LoadDoneRequestsEvent(page: _currentPage, perPage: 15),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_isLoadingMore || !_hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll > 0 && currentScroll >= maxScroll * 0.9) {
      _currentPage++;
      _loadRequests();
    }
  }

  Future<void> _refresh() async {
    _loadRequests(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Done Requests')),
      body: BlocConsumer<GeneralDistributorBloc, GeneralDistributorState>(
        listener: (context, state) {
          if (state is GeneralDistributorError) {
            _isLoadingMore = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is DoneRequestsLoaded) {
            setState(() {
              _isFirstLoad = false;
              _isLoadingMore = false;
              _hasMore = state.hasMore;

              if (_currentPage == 1) {
                _currentRequests = state.requests;
              } else {
                _currentRequests.addAll(state.requests);
              }
            });
          }
        },
        builder: (context, state) {
          // 1. Initial Loading
          if (_isFirstLoad && state is GeneralDistributorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Initial Error
          if (_isFirstLoad && state is GeneralDistributorError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          // 3. Empty State
          if (_currentRequests.isEmpty) {
            if (state is GeneralDistributorLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                // Use ListView so Pull-to-Refresh works on empty state
                children: const [
                  SizedBox(height: 100), // Push empty state down a bit
                  EmptyState(
                    icon: Icons.check_circle_outline,
                    title: 'No done requests',
                    message: 'There are no completed requests to display',
                  ),
                ],
              ),
            );
          }

          // 4. Data List
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              // Add 1 to count for bottom loader
              itemCount: _currentRequests.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _currentRequests.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final request = _currentRequests[index];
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
      elevation: 2,
      child: InkWell(
        // Added InkWell for ripple effect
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    request.requestNumber ?? 'Request #${request.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              if (request.customerName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      request.customerName!,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
              if (request.address != null) ...[
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        request.address!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              StatusBadge(
                status: request.status.name,
                type: StatusType.maintenance,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
