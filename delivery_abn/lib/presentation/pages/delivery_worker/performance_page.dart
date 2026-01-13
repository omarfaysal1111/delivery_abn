import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/orders/orders_bloc.dart';
import '../../../domain/entities/order.dart';

class PerformancePage extends StatefulWidget {
  const PerformancePage({super.key});

  @override
  State<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends State<PerformancePage> {
  @override
  void initState() {
    super.initState();
    // Load orders to calculate performance
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrdersBloc>().add(const LoadOrdersEvent());
      }
    });
  }

  Map<String, dynamic> _calculatePerformance(List<Order> orders) {
    final deliveredOrders = orders.where((o) => o.status == OrderStatus.delivered).toList();
    final totalOrders = orders.length;
    final deliveredCount = deliveredOrders.length;
    final inProgressCount = orders.where((o) => o.status == OrderStatus.shipped).length;
    final pendingCount = orders.where((o) => o.status == OrderStatus.received).length;
    
    final completionRate = totalOrders > 0 ? (deliveredCount / totalOrders * 100) : 0.0;
    
    return {
      'totalOrders': totalOrders,
      'deliveredCount': deliveredCount,
      'inProgressCount': inProgressCount,
      'pendingCount': pendingCount,
      'completionRate': completionRate,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance'),
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrdersLoaded) {
            final performance = _calculatePerformance(state.orders);

            return RefreshIndicator(
              onRefresh: () async {
                context.read<OrdersBloc>().add(const LoadOrdersEvent());
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver Performance',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildStatCard(
                      context,
                      'Total Orders',
                      '${performance['totalOrders']}',
                      Colors.blue,
                      Icons.local_shipping,
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      context,
                      'Delivered',
                      '${performance['deliveredCount']}',
                      Colors.green,
                      Icons.check_circle,
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      context,
                      'In Progress',
                      '${performance['inProgressCount']}',
                      Colors.orange,
                      Icons.directions_car,
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      context,
                      'Pending',
                      '${performance['pendingCount']}',
                      Colors.grey,
                      Icons.pending,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.trending_up, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              Text(
                                'Completion Rate',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${performance['completionRate'].toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: performance['completionRate'] / 100,
                            backgroundColor: Colors.blue.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[700]!),
                            minHeight: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('Something went wrong'));
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

