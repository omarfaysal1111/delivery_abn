import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/regional_manager/regional_manager_bloc.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/delivery_worker.dart';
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
  bool _isLoadingMore = false;
  String? _statusFilter;
  bool _showUnassignedOnly = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _scrollController.addListener(_onScroll);
    // Load delivery workers for assignment
    context.read<RegionalManagerBloc>().add(const LoadDeliveryWorkersEvent());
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
    }

    if (_isLoadingMore && !refresh) {
      // Already loading, don't trigger another request
      return;
    }

    if (!refresh && _currentPage > 1) {
      _isLoadingMore = true;
    }

    context.read<RegionalManagerBloc>().add(
      LoadDeliveryOrdersEvent(
        status: _statusFilter,
        page: _currentPage,
        perPage: 100,
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_isLoadingMore || !_hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Load more when 90% scrolled
    if (maxScroll > 0 && currentScroll >= maxScroll * 0.9) {
      setState(() {
        _currentPage++;
      });
      _loadOrders();
    }
  }

  Future<void> _refresh() async {
    _loadOrders(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<RegionalManagerBloc, RegionalManagerState>(
        listener: (context, state) {
          if (state is RegionalManagerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is WorkerAssigned) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Worker assigned successfully'),
                backgroundColor: Colors.green,
              ),
            );
            // Refresh the orders list
            _refresh();
          } else if (state is DeliveryOrdersLoaded) {
            // Update pagination state when orders are loaded
            setState(() {
              _hasMore = state.hasMore;
              _currentPage = state.currentPage;
              _isLoadingMore = false; // Reset loading flag
            });
          }
        },
        builder: (context, state) {
          if (state is RegionalManagerLoading &&
              state is! DeliveryOrdersLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RegionalManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          List<Order> orders =
              state is DeliveryOrdersLoaded ? state.orders : <Order>[];

          // Filter for unassigned orders if needed
          if (_showUnassignedOnly) {
            orders = orders.where((o) => o.deliveryDate == "null").toList();
          }

          if (orders.isEmpty && state is! RegionalManagerLoading) {
            return EmptyState(
              icon:
                  _showUnassignedOnly ? Icons.person_off : Icons.local_shipping,
              title:
                  _showUnassignedOnly
                      ? 'No unassigned orders'
                      : 'No delivery orders',
              message:
                  _showUnassignedOnly
                      ? 'All orders have been assigned to workers'
                      : 'There are no delivery orders to display',
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Column(
              children: [
                if (_showUnassignedOnly && orders.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.purple.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.purple,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${orders.length} order${orders.length != 1 ? 's' : ''} need${orders.length == 1 ? 's' : ''} worker assignment',
                            style: const TextStyle(
                              color: Colors.purple,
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
                    itemCount:
                        orders.length +
                        (_hasMore &&
                                !_showUnassignedOnly &&
                                state is DeliveryOrdersLoaded
                            ? 1
                            : 0),
                    itemBuilder: (context, index) {
                      if (index == orders.length) {
                        // Show loading indicator at the bottom when loading more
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    // Check if the order is unassigned (null or string "null")
    final bool isUnassigned =
        order.deliveryDate == null || order.deliveryDate == "null";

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
                          'Order #${order.orderId}',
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
                        const SizedBox(height: 8),
                        StatusBadge(
                          status: order.deliveryStatus.name,
                          type: StatusType.delivery,
                        ),
                        // Optional: Show delivery date if it exists
                        if (!isUnassigned) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Delivery: ${order.deliveryDate} ${order.deliveryTime ?? ""}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              // ONLY SHOW BUTTON IF DATE IS NULL
              if (isUnassigned) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAssignWorkerDialog(context, order),
                    icon: const Icon(Icons.person_add, size: 18),
                    label: const Text('Assign to Delivery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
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

  void _showAssignWorkerDialog(BuildContext context, Order order) {
    final bloc = context.read<RegionalManagerBloc>();

    showDialog(
      context: context,
      builder: (dialogContext) => _AssignWorkerDialog(order: order, bloc: bloc),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Filter Orders'),
            content: DropdownButtonFormField<String>(
              value: _statusFilter,
              decoration: const InputDecoration(
                labelText: 'Delivery Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'received', child: Text('Received')),
                DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
              ],
              onChanged: (value) {
                setState(() {
                  _statusFilter = value;
                });
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _statusFilter = null;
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

class _AssignWorkerDialog extends StatefulWidget {
  final Order order;
  final RegionalManagerBloc bloc;

  const _AssignWorkerDialog({required this.order, required this.bloc});

  @override
  State<_AssignWorkerDialog> createState() => _AssignWorkerDialogState();
}

class _AssignWorkerDialogState extends State<_AssignWorkerDialog> {
  DeliveryWorker? _selectedWorker;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<Order> _workerAssignments = [];
  bool _loadingAssignments = false;

  // Worker schedule: 8 hours per day, starting at 8 AM
  static const int _workStartHour = 8;
  static const int _workEndHour = 16; // 8 AM to 4 PM = 8 hours
  static const int _orderDurationHours = 2;

  @override
  void initState() {
    super.initState();
    // Load workers if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.bloc.add(const LoadDeliveryWorkersEvent());
    });
  }

  void _loadWorkerAssignments(String workerId) {
    setState(() {
      _loadingAssignments = true;
    });

    // Load worker assignments for the selected date if date is selected
    if (_selectedDate != null) {
      // We'll need to get assignments and filter by date
      // For now, we'll use the activeAssignments from the worker if available
      // In a real scenario, you'd call an API to get assignments for a specific date
      setState(() {
        _loadingAssignments = false;
        // Get assignments from worker's activeAssignments if available
        _workerAssignments = _selectedWorker?.activeAssignments ?? [];
      });
    } else {
      setState(() {
        _loadingAssignments = false;
        _workerAssignments = [];
      });
    }
  }

  List<TimeOfDay> _getAvailableTimeSlots() {
    if (_selectedDate == null || _selectedWorker == null) {
      return [];
    }

    // Get existing assignments for the selected date
    final selectedDateStr =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

    final existingAssignments =
        _workerAssignments.where((order) {
          if (order.deliveryDate == null) return false;
          return order.deliveryDate == selectedDateStr;
        }).toList();

    // Calculate occupied time slots (each order takes 2 hours)
    final occupiedSlots = <TimeOfDay>[];
    for (var order in existingAssignments) {
      if (order.deliveryTime != null) {
        final timeParts = order.deliveryTime!.split(':');
        if (timeParts.length == 2) {
          final hour = int.tryParse(timeParts[0]);
          final minute = int.tryParse(timeParts[1]);
          if (hour != null && minute != null) {
            final startTime = TimeOfDay(hour: hour, minute: minute);
            // Mark this slot and the next hour as occupied (2 hours total)
            occupiedSlots.add(startTime);
            // Add the next hour slot
            if (hour + 1 < _workEndHour) {
              occupiedSlots.add(TimeOfDay(hour: hour + 1, minute: minute));
            }
          }
        }
      }
    }

    // Generate available time slots (every hour from 8 AM to 4 PM, excluding occupied)
    final availableSlots = <TimeOfDay>[];
    for (int hour = _workStartHour; hour < _workEndHour; hour++) {
      final slot = TimeOfDay(hour: hour, minute: 0);
      // Check if this slot conflicts with any existing assignment
      bool isOccupied = false;
      for (var occupied in occupiedSlots) {
        if (occupied.hour == slot.hour) {
          isOccupied = true;
          break;
        }
        // Also check if this slot would overlap with a 2-hour assignment
        if (occupied.hour < slot.hour &&
            occupied.hour + _orderDurationHours > slot.hour) {
          isOccupied = true;
          break;
        }
      }
      if (!isOccupied) {
        availableSlots.add(slot);
      }
    }

    return availableSlots;
  }

  bool _isTimeSlotAvailable(TimeOfDay time) {
    final availableSlots = _getAvailableTimeSlots();
    return availableSlots.any((slot) => slot.hour == time.hour);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedTime = null; // Reset time when date changes
        if (_selectedWorker != null) {
          _loadWorkerAssignments(_selectedWorker!.id);
        }
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final availableSlots = _getAvailableTimeSlots();

    if (availableSlots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No available time slots for this date. Worker is fully booked.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show custom time picker with available slots
    final TimeOfDay? picked = await showDialog<TimeOfDay>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Select Delivery Time'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Available time slots (2 hours per delivery):',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        availableSlots.map((slot) {
                          return ChoiceChip(
                            label: Text(
                              '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                            ),
                            selected: _selectedTime?.hour == slot.hour,
                            onSelected: (selected) {
                              if (selected) {
                                Navigator.pop(context, slot);
                              }
                            },
                          );
                        }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _assignWorker() {
    if (_selectedWorker == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a worker'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a delivery date'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a delivery time'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Validate time slot is still available
    if (!_isTimeSlotAvailable(_selectedTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selected time slot is no longer available. Please select another time.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate delivery_id is present
    if (widget.order.deliveryId == null || widget.order.deliveryId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Order does not have a delivery ID. Cannot assign to worker.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final deliveryDate =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
    final deliveryTime =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

    widget.bloc.add(
      AssignToWorkerEvent(
        orderId:
            widget
                .order
                .orderId, // Use orderId (order_id from API) instead of id
        deliveryId: widget.order.deliveryId!, // Include delivery_id
        workerId: _selectedWorker!.id,
        deliveryDate: deliveryDate,
        deliveryTime: deliveryTime,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.bloc,
      child: BlocBuilder<RegionalManagerBloc, RegionalManagerState>(
        builder: (context, state) {
          List<DeliveryWorker> workers = [];

          if (state is DeliveryWorkersLoaded) {
            workers = state.workers;
          } else if (state is! DeliveryWorkersLoaded &&
              state is! RegionalManagerLoading) {
            // Load workers if not already loaded
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<RegionalManagerBloc>().add(
                const LoadDeliveryWorkersEvent(),
              );
            });
          }

          if (state is RegionalManagerLoading && workers.isEmpty) {
            return const AlertDialog(
              content: SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          if (workers.isEmpty) {
            return AlertDialog(
              title: const Text('No Workers Available'),
              content: const Text(
                'There are no delivery workers available to assign.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            );
          }

          return AlertDialog(
            title: const Text('Assign Delivery Worker'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${widget.order.orderNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Select Worker',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: workers.length,
                        itemBuilder: (context, index) {
                          final worker = workers[index];
                          final isSelected = _selectedWorker?.id == worker.id;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  isSelected
                                      ? Colors.purple
                                      : Colors.purple.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                color:
                                    isSelected ? Colors.white : Colors.purple,
                              ),
                            ),
                            title: Text(worker.name),
                            subtitle:
                                worker.phone != null
                                    ? Text(worker.phone!)
                                    : null,
                            trailing:
                                isSelected
                                    ? const Icon(
                                      Icons.check_circle,
                                      color: Colors.purple,
                                    )
                                    : null,
                            selected: isSelected,
                            onTap: () {
                              setState(() {
                                _selectedWorker = worker;
                                _selectedTime =
                                    null; // Reset time when worker changes
                                if (_selectedDate != null) {
                                  _loadWorkerAssignments(worker.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Delivery Schedule (Required)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Worker schedule: 8:00 AM - 4:00 PM (2 hours per delivery)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _selectDate(context),
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(
                              _selectedDate != null
                                  ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                  : 'Select Date *',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  _selectedDate == null ? Colors.orange : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _selectedDate != null && _selectedWorker != null
                                    ? () => _selectTime(context)
                                    : null,
                            icon: const Icon(Icons.access_time, size: 18),
                            label: Text(
                              _selectedTime != null
                                  ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
                                  : 'Select Time *',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  _selectedTime == null ? Colors.orange : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedWorker != null && _selectedDate != null) ...[
                      const SizedBox(height: 12),
                      _buildAvailabilityInfo(),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed:
                    _selectedWorker != null &&
                            _selectedDate != null &&
                            _selectedTime != null
                        ? _assignWorker
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Assign'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvailabilityInfo() {
    final availableSlots = _getAvailableTimeSlots();
    final occupiedCount = _workEndHour - _workStartHour - availableSlots.length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            availableSlots.isEmpty
                ? Colors.red.withOpacity(0.1)
                : Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              availableSlots.isEmpty
                  ? Colors.red.withOpacity(0.3)
                  : Colors.green.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                availableSlots.isEmpty ? Icons.warning : Icons.info_outline,
                size: 16,
                color: availableSlots.isEmpty ? Colors.red : Colors.green,
              ),
              const SizedBox(width: 8),
              Text(
                availableSlots.isEmpty
                    ? 'Worker is fully booked for this date'
                    : '${availableSlots.length} time slot${availableSlots.length != 1 ? 's' : ''} available',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: availableSlots.isEmpty ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
          if (occupiedCount > 0) ...[
            const SizedBox(height: 4),
            Text(
              '$occupiedCount slot${occupiedCount != 1 ? 's' : ''} already assigned',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }
}
