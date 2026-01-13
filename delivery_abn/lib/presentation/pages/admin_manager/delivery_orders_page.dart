import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/admin_manager/admin_manager_bloc.dart';
import '../../../domain/entities/order.dart';
import '../order_detail_page.dart';

class DeliveryOrdersPage extends StatefulWidget {
  const DeliveryOrdersPage({super.key});

  @override
  State<DeliveryOrdersPage> createState() => _DeliveryOrdersPageState();
}

class _DeliveryOrdersPageState extends State<DeliveryOrdersPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _hasMore = true;
  String? _statusFilter;
  String? _deliveryStatusFilter;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _scrollController.addListener(_onScroll);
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
    }
    context.read<AdminManagerBloc>().add(
      LoadDeliveryOrdersEvent(
        status: _statusFilter,
        deliveryStatus: _deliveryStatusFilter,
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
        _loadOrders();
      }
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
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog();
            },
          ),
        ],
      ),
      body: BlocConsumer<AdminManagerBloc, AdminManagerState>(
        listener: (context, state) {
          if (state is AdminManagerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminManagerLoading && state is! DeliveryOrdersLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AdminManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final orders =
              state is DeliveryOrdersLoaded ? state.orders : <Order>[];

          if (orders.isEmpty && state is! AdminManagerLoading) {
            return const EmptyState(
              icon: Icons.local_shipping,
              title: 'No delivery orders',
              message: 'There are no delivery orders to display',
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: orders.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == orders.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final order = orders[index];
                return _buildOrderCard(context, order);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          'Order #${order.orderNumber}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (order.customerName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Customer: ${order.customerName}'),
            ],
            if (order.address.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(order.address, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 8),
            StatusBadge(
              status: order.deliveryStatus.name,
              type: StatusType.delivery,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (_) => OrderDetailPage(order: order),
          //   ),
          // );
        },
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Filter Orders'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _deliveryStatusFilter,
                  decoration: const InputDecoration(
                    labelText: 'Delivery Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All')),
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'received',
                      child: Text('Received'),
                    ),
                    DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                    DropdownMenuItem(
                      value: 'delivered',
                      child: Text('Delivered'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _deliveryStatusFilter = value;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _deliveryStatusFilter = null;
                  });
                  Navigator.pop(context);
                  _refresh();
                },
                child: const Text('Clear'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _refresh();
                },
                child: const Text('Apply'),
              ),
            ],
          ),
    );
  }
}
