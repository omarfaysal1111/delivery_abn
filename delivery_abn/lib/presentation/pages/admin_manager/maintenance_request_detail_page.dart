import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../bloc/admin_manager/admin_manager_bloc.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/city.dart';

class MaintenanceRequestDetailPage extends StatefulWidget {
  final String requestId;

  const MaintenanceRequestDetailPage({
    super.key,
    required this.requestId,
  });

  @override
  State<MaintenanceRequestDetailPage> createState() =>
      _MaintenanceRequestDetailPageState();
}

class _MaintenanceRequestDetailPageState
    extends State<MaintenanceRequestDetailPage> {
  // Local state to persist data across Bloc state changes
  MaintenanceRequest? _request;
  String? _selectedCityId;
  List<City> _cities = [];

  @override
  void initState() {
    super.initState();
    context
        .read<AdminManagerBloc>()
        .add(LoadMaintenanceRequestDetailEvent(widget.requestId));
    context.read<AdminManagerBloc>().add(const LoadCitiesEvent());
  }

  void _assignToCity() {
    if (_selectedCityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a city'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<AdminManagerBloc>().add(
          AssignToCityEvent(
            requestId: widget.requestId,
            cityId: _selectedCityId!,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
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
          } else if (state is CityAssigned) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully assigned to city'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is MaintenanceRequestDetailLoaded) {
            // Update local state so UI persists when other events fire
            setState(() {
              _request = state.request;
            });
          } else if (state is CitiesLoaded) {
            setState(() {
              _cities = state.cities;
            });
          }
        },
        builder: (context, state) {
          // 1. Handle Initial Loading (only if we have no data yet)
          if (_request == null && (state is AdminManagerLoading || state is AdminManagerInitial)) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Handle Error (only if we have no data yet)
          if (_request == null && state is AdminManagerError) {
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
                        context.read<AdminManagerBloc>().add(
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

          // 3. Render Data (Using local _request variable) 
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
                                _request!.requestNumber ??
                                    'Request #${_request!.id}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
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
                          _buildDetailRow(
                              'Customer',
                              _request!.customerName ?? 'N/A',
                              Icons.person),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                              'Phone',
                              _request!.customerPhone ?? 'N/A',
                              Icons.phone),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                              'Address',
                              _request!.address ?? 'N/A',
                              Icons.location_on),
                          if (_request!.cityName != null) ...[
                            const SizedBox(height: 12),
                            _buildDetailRow(
                                'City',
                                _request!.cityName!,
                                Icons.location_city),
                          ],
                          if (_request!.workshopName != null) ...[
                            const SizedBox(height: 12),
                            _buildDetailRow(
                                'Workshop',
                                _request!.workshopName!,
                                Icons.build),
                          ],
                          if (_request!.region != null) ...[
                            const SizedBox(height: 12),
                            _buildDetailRow(
                                'Region',
                                _request!.region!,
                                Icons.map),
                          ],
                          if (_request!.notes != null &&
                              _request!.notes!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _buildDetailRow(
                                'Notes',
                                _request!.notes!,
                                Icons.note),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Assign to City Section
                  if (_request!.cityId == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assign to City',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            if (_cities.isEmpty &&
                                state is AdminManagerLoading)
                              const Center(child: CircularProgressIndicator())
                            else
                              DropdownButtonFormField<String>(
                                value: _selectedCityId,
                                decoration: const InputDecoration(
                                  labelText: 'Select City',
                                  border: OutlineInputBorder(),
                                ),
                                items: _cities.map((city) {
                                  return DropdownMenuItem<String>(
                                    value: city.id,
                                    child: Text(city.name),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCityId = value;
                                  });
                                },
                              ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: 'Assign to City',
                              onPressed: _assignToCity,
                              icon: Icons.location_city,
                              // Disable button if loading
                              isLoading: state is AdminManagerLoading, 
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          }

          // Fallback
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