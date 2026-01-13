import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/general_distributor/general_distributor_bloc.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/city.dart';
import '../order_detail_page.dart';

class DeliveryOrdersPage extends StatefulWidget {
  const DeliveryOrdersPage({super.key});

  @override
  State<DeliveryOrdersPage> createState() => _DeliveryOrdersPageState();
}

class _DeliveryOrdersPageState extends State<DeliveryOrdersPage> {
  final ScrollController _scrollController = ScrollController();

  // Local state to persist data even when Bloc state changes to 'CitiesLoaded'
  List<Order> _currentOrders = [];

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // Filters
  String? _statusFilter;
  bool _showUnassignedOnly = false;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _scrollController.addListener(_onScroll);
    // REMOVED: context.read<GeneralDistributorBloc>().add(const LoadCitiesEvent());
    // We will load cities only when the dialog opens to prevent state conflicts.
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadOrders({bool refresh = false}) {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _isLoadingMore = false;
      // If refreshing, we might want to clear the list or keep it until new data arrives
      // keeping it improves UX (no flickering)
    }

    if (_isLoadingMore && !refresh) return;

    if (!refresh && _currentPage > 1) {
      _isLoadingMore = true;
      // Force UI update to show bottom loader
      setState(() {});
    }

    context.read<GeneralDistributorBloc>().add(
      LoadDeliveryOrdersEvent(
        status: _statusFilter,
        // IMPORTANT: You must update your LoadDeliveryOrdersEvent to accept this parameter
        // This ensures the server gives us the correct paginated data
        // unassignedOnly: _showUnassignedOnly,
        page: _currentPage,
        perPage: 20,
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_isLoadingMore || !_hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll > 0 && currentScroll >= maxScroll * 0.9) {
      _currentPage++;
      _loadOrders();
    }
  }

  Future<void> _refresh() async {
    _loadOrders(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Orders'),
        actions: [
          IconButton(
            icon: Icon(
              _showUnassignedOnly
                  ? Icons.filter_alt
                  : Icons.filter_alt_outlined,
            ),
            color: _showUnassignedOnly ? Colors.orange : null,
            onPressed: () {
              setState(() {
                _showUnassignedOnly = !_showUnassignedOnly;
                // Reset pagination and reload from server when filter changes
                _currentPage = 1;
                _hasMore = true;
                _currentOrders.clear(); // Clear list to show loading state
                _isFirstLoad = true;
              });
              _loadOrders();
            },
            tooltip:
                _showUnassignedOnly
                    ? 'Show All Orders'
                    : 'Show Unassigned Only',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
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
          } else if (state is OrderAssignedToCity) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Order assigned to city successfully'),
                backgroundColor: Colors.green,
              ),
            );
            _refresh();
          } else if (state is DeliveryOrdersLoaded) {
            setState(() {
              _isFirstLoad = false;
              _isLoadingMore = false;
              _hasMore = state.hasMore;

              if (_currentPage == 1) {
                _currentOrders = state.orders;
              } else {
                _currentOrders.addAll(state.orders);
              }
            });
          } else if (state is DashboardWithAllDataLoaded) {
            // Handle initial dashboard load if applicable
            setState(() {
              _isFirstLoad = false;
              _isLoadingMore = false;
              _hasMore = state.hasMoreDeliveryOrders;
              _currentOrders = state.deliveryOrders;
            });
          }
        },
        builder: (context, state) {
          // 1. Handle Initial Loading
          if (_isFirstLoad && state is GeneralDistributorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Handle Initial Error
          if (_isFirstLoad && state is GeneralDistributorError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          // 3. Handle Empty State
          if (_currentOrders.isEmpty) {
            // If we are currently loading the filtered list, show spinner
            if (state is GeneralDistributorLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return EmptyState(
              icon:
                  _showUnassignedOnly
                      ? Icons.location_off
                      : Icons.local_shipping,
              title:
                  _showUnassignedOnly
                      ? 'No unassigned orders'
                      : 'No delivery orders',
              message:
                  _showUnassignedOnly
                      ? 'All orders have been assigned to cities'
                      : 'There are no delivery orders to display',
            );
          }

          // 4. Client-side filtering fallback (If you can't update backend API yet)
          // If you updated the backend, this local filtering is redundant but harmless
          List<Order> displayOrders = _currentOrders;
          if (_showUnassignedOnly) {
            // Note: Ideally this filtering happens on server so pagination works
            displayOrders =
                _currentOrders
                    .where((o) => o.area == null || o.area!.isEmpty)
                    .toList();
          }

          if (displayOrders.isEmpty && _showUnassignedOnly) {
            return EmptyState(
              icon: Icons.location_off,
              title: 'No unassigned orders loaded',
              message: 'Try scrolling down or refreshing to find more.',
            );
          }

          // 5. Render List
          return RefreshIndicator(
            onRefresh: _refresh,
            child: Column(
              children: [
                if (_showUnassignedOnly)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Showing Unassigned Orders Only',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    // Add +1 for the loading indicator at bottom
                    itemCount: displayOrders.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == displayOrders.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final order = displayOrders[index];
                      return _buildOrderCard(context, order);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final needsAssignment = order.area == null || order.area!.isEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: needsAssignment ? 3 : 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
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
                        if (order.customerName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            order.customerName,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                        if (order.address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            order.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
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
                        const SizedBox(height: 8),
                        StatusBadge(
                          status: order.deliveryStatus.name,
                          type: StatusType.delivery,
                        ),
                      ],
                    ),
                  ),
                  if (needsAssignment)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_city,
                        color: Colors.orange,
                        size: 24,
                      ),
                    ),
                ],
              ),
              if (needsAssignment) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAssignCityDialog(context, order),
                    icon: const Icon(Icons.location_city, size: 18),
                    label: const Text('Assign to City'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAssignCityDialog(BuildContext context, Order order) {
    final bloc = context.read<GeneralDistributorBloc>();

    // Trigger the load cities event here, specifically for the dialog
    bloc.add(const LoadCitiesEvent());

    showDialog(
      context: context,
      builder:
          (dialogContext) => BlocProvider.value(
            value: bloc,
            child: BlocBuilder<GeneralDistributorBloc, GeneralDistributorState>(
              // Only rebuild for city-related states to avoid unnecessary checks
              buildWhen:
                  (previous, current) =>
                      current is CitiesLoaded ||
                      current is GeneralDistributorLoading ||
                      current is GeneralDistributorError,
              builder: (context, state) {
                List<City> cities = [];
                bool isLoading = false;

                if (state is GeneralDistributorLoading) {
                  isLoading = true;
                } else if (state is CitiesLoaded) {
                  cities = state.cities;
                } else if (state is GeneralDistributorError) {
                  // Optional: Handle error inside dialog or just close it
                }

                // If we are loading and have no data
                if (isLoading && cities.isEmpty) {
                  return const AlertDialog(
                    content: SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                if (!isLoading &&
                    cities.isEmpty &&
                    state is! GeneralDistributorError) {
                  // Fallback if data isn't loaded yet but state isn't loading
                  // This prevents blank dialogs
                  return const AlertDialog(
                    content: SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                return _AssignCityDialog(
                  order: order,
                  cities: cities,
                  bloc: bloc,
                );
              },
            ),
          ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Filter Orders'),
            content: DropdownButtonFormField<String?>(
              value: _statusFilter,
              decoration: const InputDecoration(
                labelText: 'Delivery Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem<String?>(value: null, child: Text('All')),
                DropdownMenuItem<String?>(
                  value: 'pending',
                  child: Text('Pending'),
                ),
                DropdownMenuItem<String?>(
                  value: 'received',
                  child: Text('Received'),
                ),
                DropdownMenuItem<String?>(
                  value: 'shipped',
                  child: Text('Shipped'),
                ),
                DropdownMenuItem<String?>(
                  value: 'delivered',
                  child: Text('Delivered'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _statusFilter = value;
                  // Reset everything when filter changes
                  _currentPage = 1;
                  _hasMore = true;
                  _currentOrders.clear();
                  _isFirstLoad = true;
                });
                Navigator.pop(context); // Close dialog first
                _loadOrders(); // Then load
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _statusFilter = null;
                    _currentPage = 1;
                    _hasMore = true;
                    _currentOrders.clear();
                    _isFirstLoad = true;
                  });
                  Navigator.pop(context);
                  _loadOrders();
                },
                child: const Text('Clear Filter'),
              ),
            ],
          ),
    );
  }
}

class _AssignCityDialog extends StatefulWidget {
  final Order order;
  final List<City> cities;
  final GeneralDistributorBloc bloc;

  const _AssignCityDialog({
    required this.order,
    required this.cities,
    required this.bloc,
  });

  @override
  State<_AssignCityDialog> createState() => _AssignCityDialogState();
}

class _AssignCityDialogState extends State<_AssignCityDialog> {
  String? _selectedCityId;
  String? _selectedDeliveryType;

  void _assignCity() {
    if (_selectedCityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a city'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedDeliveryType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a delivery type'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    widget.bloc.add(
      AssignOrderToCityEvent(
        orderId: widget.order.orderId,
        cityId: _selectedCityId!,
        deliveryType: _selectedDeliveryType!,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign Order to City'),
      contentPadding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child: IntrinsicHeight(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${widget.order.orderNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Select City',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedCityId,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items:
                        widget.cities.map((city) {
                          return DropdownMenuItem<String>(
                            value: city.id,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_city,
                                  size: 20,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 12),
                                Text(city.name),
                              ],
                            ),
                          );
                        }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCityId = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Delivery Type',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedDeliveryType,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem<String>(
                        value: 'delivery_only',
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_shipping,
                              size: 20,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 12),
                            Text('Delivery Only'),
                          ],
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: 'delivery_and_installation',
                        child: Row(
                          children: [
                            Icon(
                              Icons.build,
                              size: 20,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 12),
                            Text('Delivery & Installation'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedDeliveryType = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: (_selectedCityId != null && _selectedDeliveryType != null) ? _assignCity : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('Assign'),
        ),
      ],
    );
  }
}
