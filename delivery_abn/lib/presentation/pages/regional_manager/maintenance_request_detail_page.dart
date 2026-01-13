import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';
import '../../bloc/regional_manager/regional_manager_bloc.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/workshop.dart';
import '../../../domain/entities/delivery_worker.dart';

class MaintenanceRequestDetailPage extends StatefulWidget {
  final String requestId;

  const MaintenanceRequestDetailPage({
    super.key,
    required this.requestId,
  });

  @override
  State<MaintenanceRequestDetailPage> createState() => _MaintenanceRequestDetailPageState();
}

class _MaintenanceRequestDetailPageState extends State<MaintenanceRequestDetailPage> {
  // Local state to persist data across Bloc state changes
  MaintenanceRequest? _request;
  List<Workshop> _workshops = [];
  List<DeliveryWorker> _deliveryWorkers = [];
  
  // Form fields
  String? _selectedWorkshopId;
  String? _selectedDeliveryWorkerId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Trigger initial data loads
    final bloc = context.read<RegionalManagerBloc>();
    bloc.add(LoadMaintenanceRequestDetailEvent(widget.requestId));
    bloc.add(const LoadWorkshopsEvent());
    bloc.add(const LoadDeliveryWorkersEvent());
  }

  void _assignToWorkshop() {
    if (_selectedWorkshopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a workshop'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<RegionalManagerBloc>().add(
          AssignToWorkshopEvent(
            requestId: widget.requestId,
            workshopId: _selectedWorkshopId!,
          ),
        );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _createDelivery() {
    if (_formKey.currentState?.validate() != true) return;

    if (_selectedDeliveryWorkerId == null || _selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final timeStr = '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

    context.read<RegionalManagerBloc>().add(
          CreateDeliveryEvent(
            requestId: widget.requestId,
            deliveryWorkerId: _selectedDeliveryWorkerId!,
            deliveryDate: dateStr,
            deliveryTime: timeStr,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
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
          } else if (state is WorkshopAssigned) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully assigned to workshop'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is DeliveryCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Delivery created successfully'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is WorkshopAssigned) {
            // Refresh details to update UI state
            context.read<RegionalManagerBloc>().add(
                LoadMaintenanceRequestDetailEvent(widget.requestId));
          }
          
          // Data Loading Handlers - Save to local state
          else if (state is WorkshopsLoaded) {
            setState(() => _workshops = state.workshops);
          } else if (state is DeliveryWorkersLoaded) {
            setState(() => _deliveryWorkers = state.workers);
          } else if (state is MaintenanceRequestDetailLoaded) {
            setState(() => _request = state.request);
          }
        },
        builder: (context, state) {
          // If we have an error and NO data, show the error screen
          if (state is RegionalManagerError && _request == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<RegionalManagerBloc>().add(
                              LoadMaintenanceRequestDetailEvent(widget.requestId),
                            );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Main Check: Do we have the request data?
          // We use _request (local variable) instead of checking state type
          if (_request != null) {

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Request Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _request!.requestNumber ?? 'Request #${_request!.id}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            StatusBadge(
                              status: _request!.status.name,
                              type: StatusType.maintenance,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Customer', _request!.customerName ?? 'N/A', Icons.person),
                        const SizedBox(height: 12),
                        _buildDetailRow('Phone', _request!.customerPhone ?? 'N/A', Icons.phone),
                        const SizedBox(height: 12),
                        _buildDetailRow('Address', _request!.address ?? 'N/A', Icons.location_on),
                        if (_request!.cityName != null) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('City', _request!.cityName!, Icons.location_city),
                        ],
                        if (_request!.workshopName != null) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Workshop', _request!.workshopName!, Icons.build),
                        ],
                        if (_request!.notes != null && _request!.notes!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Notes', _request!.notes!, Icons.note),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Assign to Workshop Section
                if (_request!.workshopId == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assign to Workshop',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (_workshops.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text("Loading workshops..."),
                            )
                          else
                            DropdownButtonFormField<String>(
                              value: _selectedWorkshopId,
                              decoration: const InputDecoration(
                                labelText: 'Select Workshop',
                                border: OutlineInputBorder(),
                              ),
                              items: _workshops.map((workshop) {
                                return DropdownMenuItem<String>(
                                  value: workshop.id,
                                  child: Text(workshop.name),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedWorkshopId = value;
                                });
                              },
                            ),
                          const SizedBox(height: 16),
                          CustomButton(
                            text: 'Assign to Workshop',
                            onPressed: _assignToWorkshop,
                            icon: Icons.build,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Create Delivery Section
                if (_request!.workshopId != null && _request!.status.name == 'done')
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create Delivery',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            if (_deliveryWorkers.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text("Loading workers..."),
                              )
                            else
                              DropdownButtonFormField<String>(
                                value: _selectedDeliveryWorkerId,
                                decoration: const InputDecoration(
                                  labelText: 'Delivery Worker',
                                  border: OutlineInputBorder(),
                                ),
                                items: _deliveryWorkers.map((worker) {
                                  return DropdownMenuItem<String>(
                                    value: worker.id,
                                    child: Text(worker.name),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedDeliveryWorkerId = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return 'Please select a delivery worker';
                                  }
                                  return null;
                                },
                              ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: _selectDate,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Delivery Date',
                                  border: OutlineInputBorder(),
                                  suffixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text(
                                  _selectedDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                                      : 'Select date',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: _selectTime,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Delivery Time',
                                  border: OutlineInputBorder(),
                                  suffixIcon: Icon(Icons.access_time),
                                ),
                                child: Text(
                                  _selectedTime != null
                                      ? _selectedTime!.format(context)
                                      : 'Select time',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: 'Create Delivery',
                              onPressed: _createDelivery,
                              icon: Icons.local_shipping,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
          }

          // Fallback: Show loading
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

