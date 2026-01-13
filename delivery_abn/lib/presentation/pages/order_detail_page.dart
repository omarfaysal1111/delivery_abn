import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders/orders_bloc.dart';
import '../bloc/location/location_bloc.dart';
import '../bloc/camera/camera_bloc.dart';
import '../widgets/custom_button.dart';

class OrderDetailPage extends StatefulWidget {
  final Order order;

  const OrderDetailPage({super.key, required this.order});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  GoogleMapController? _mapController;
  bool _isTripStarted = false;
  String? _photoPath;
  LocationBloc? _locationBloc;
  Location? _currentLocation;
  DateTime? _scheduledDateTime;

  DateTime? _parseScheduledDateTime() {
    final date = widget.order.deliveryDate;
    if (date == null || date.isEmpty) return null;
    final time = widget.order.deliveryTime;
    final isoCandidate =
        time != null && time.isNotEmpty ? '${date}T$time' : date;
    try {
      return DateTime.parse(isoCandidate).toLocal();
    } catch (_) {
      if (time == null || time.isEmpty) return null;
      try {
        return DateTime.parse('$date $time').toLocal();
      } catch (_) {
        return null;
      }
    }
  }

  bool get _isScheduledTimeReached {
    if (_scheduledDateTime == null) return true;
    return !DateTime.now().isBefore(_scheduledDateTime!);
  }

  String? get _scheduledTimeLabel {
    if (_scheduledDateTime == null) return null;
    return DateFormat('yyyy-MM-dd HH:mm').format(_scheduledDateTime!);
  }

  @override
  void initState() {
    super.initState();
    _isTripStarted = widget.order.deliveryStatus == OrderStatus.shipped;
    _scheduledDateTime = _parseScheduledDateTime();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Store bloc reference when dependencies are available
    if (_locationBloc == null) {
      _locationBloc = context.read<LocationBloc>();

      // Start location tracking if needed (after dependencies are available)
      if (_isTripStarted) {
        _locationBloc!.add(SetActiveOrderEvent(widget.order.id));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _locationBloc != null) {
            _locationBloc!.add(const StartLocationTrackingEvent());
          }
        });
      }
    }
  }

  @override
  void dispose() {
    // Stop location tracking if started, using stored bloc reference
    if (_isTripStarted && _locationBloc != null) {
      _locationBloc!.add(const StopLocationTrackingEvent());
    }
    _locationBloc?.add(const SetActiveOrderEvent(null));
    _mapController?.dispose();
    super.dispose();
  }

  void _startTrip() {
    if (!mounted) return;
    // if (!_isScheduledTimeReached) {
    //   final scheduledLabel = _scheduledTimeLabel;
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text(
    //         scheduledLabel != null
    //             ? 'You can start this delivery after $scheduledLabel.'
    //             : 'You cannot start this delivery yet.',
    //       ),
    //       backgroundColor: Colors.orange,
    //     ),
    //   );
    //   return;
    // }

    final ordersState = context.read<OrdersBloc>().state;
    if (_hasAnotherActiveTrip(ordersState)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please finish the current trip before starting a new one.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<OrdersBloc>().add(StartTripEvent(widget.order.id));
    _locationBloc?.add(SetActiveOrderEvent(widget.order.id));
    _locationBloc?.add(const StartLocationTrackingEvent());
    if (mounted) {
      setState(() {
        _isTripStarted = true;
      });
    }
  }

  void _takePhoto() {
    context.read<CameraBloc>().add(const TakePhotoEvent());
  }

  void _confirmArrival() {
    if (_photoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a photo first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<OrdersBloc>().add(
      ConfirmArrivalEvent(orderId: widget.order.id, photoPath: _photoPath!),
    );
  }

  Future<void> _openInGoogleMaps() async {
    final destination = Uri.encodeComponent(widget.order.address);
    final url =
        _currentLocation != null
            ? 'https://www.google.com/maps/dir/?api=1&origin=${_currentLocation!.latitude},${_currentLocation!.longitude}&destination=$destination&travelmode=driving'
            : 'https://www.google.com/maps/dir/?api=1&destination=$destination&travelmode=driving';

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Google Maps'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _hasAnotherActiveTrip(OrdersState state) {
    if (state is OrdersLoaded) {
      return state.orders.any(
        (order) =>
            order.deliveryStatus == OrderStatus.shipped &&
            order.id != widget.order.id,
      );
    }
    return false;
  }

  Order _getCurrentOrder(OrdersState ordersState) {
    if (ordersState is OrdersLoaded) {
      final matchingOrders = ordersState.orders.where(
        (o) => o.id == widget.order.id,
      );
      if (matchingOrders.isNotEmpty) {
        return matchingOrders.first;
      }
      // Order not found in the list, return the original widget.order
      return widget.order;
    } else if (ordersState is TripStarted &&
        ordersState.order.id == widget.order.id) {
      return ordersState.order;
    } else if (ordersState is ArrivalConfirmed &&
        ordersState.order.id == widget.order.id) {
      return ordersState.order;
    }
    return widget.order;
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = context.watch<OrdersBloc>().state;
    final currentOrder = _getCurrentOrder(ordersState);
    // final hasAnotherActiveTrip = _hasAnotherActiveTrip(ordersState);
    // final isScheduledTimeReached = _isScheduledTimeReached;

    return Scaffold(
      appBar: AppBar(title: Text('Order #${currentOrder.orderNumber}')),
      body: MultiBlocListener(
        listeners: [
          BlocListener<OrdersBloc, OrdersState>(
            listener: (context, state) {
              if (state is TripStarted && state.order.id == widget.order.id) {
                if (mounted) {
                  setState(() {
                    _isTripStarted = true;
                  });
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trip started successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is ArrivalConfirmed &&
                  state.order.id == widget.order.id) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Arrival confirmed successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
                _locationBloc?.add(const StopLocationTrackingEvent());
                _locationBloc?.add(const SetActiveOrderEvent(null));
                if (mounted) {
                  Navigator.of(context).pop();
                }
              } else if (state is OrdersError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          BlocListener<CameraBloc, CameraState>(
            listener: (context, state) {
              if (state is PhotoTaken) {
                if (mounted) {
                  setState(() {
                    _photoPath = state.photoPath;
                  });
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Photo captured successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is CameraError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Map Section
              SizedBox(
                height: 300,
                child: BlocBuilder<LocationBloc, LocationState>(
                  builder: (context, locationState) {
                    // Default location (Jeddah center) - in production, you'd geocode the address
                    LatLng defaultLocation = const LatLng(21.4858, 39.1925);
                    LatLng? currentLocation;

                    if (locationState is LocationUpdated) {
                      _currentLocation = locationState.location;
                      currentLocation = LatLng(
                        locationState.location.latitude,
                        locationState.location.longitude,
                      );
                    } else if (locationState is LocationLoaded) {
                      _currentLocation = locationState.location;
                      currentLocation = LatLng(
                        locationState.location.latitude,
                        locationState.location.longitude,
                      );
                    }

                    return GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: currentLocation ?? defaultLocation,
                        zoom: 14,
                      ),
                      onMapCreated: (controller) {
                        _mapController = controller;
                      },
                      markers: {
                        Marker(
                          markerId: const MarkerId('delivery'),
                          position: defaultLocation,
                          infoWindow: InfoWindow(
                            title: 'Delivery Address',
                            snippet: currentOrder.address,
                          ),
                        ),
                        if (_isTripStarted && currentLocation != null)
                          Marker(
                            markerId: const MarkerId('current'),
                            position: currentLocation!,
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueBlue,
                            ),
                            infoWindow: const InfoWindow(
                              title: 'Your Location',
                            ),
                          ),
                      },
                      myLocationEnabled: _isTripStarted,
                      myLocationButtonEnabled: _isTripStarted,
                    );
                  },
                ),
              ),

              // Order Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      'Order Number',
                      currentOrder.orderId,
                      Icons.receipt,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Customer',
                      currentOrder.customerName,
                      Icons.person,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Phone',
                      currentOrder.customerPhone,
                      Icons.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Address',
                      currentOrder.address,
                      Icons.location_on,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Status',
                      currentOrder.deliveryStatus
                          .toString()
                          .split('.')
                          .last
                          .toUpperCase(),
                      Icons.info,
                    ),
                    if (currentOrder.deliveryDate != null) ...[
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        'Delivery Date',
                        currentOrder.deliveryDate!,
                        Icons.calendar_today,
                      ),
                    ],
                    if (currentOrder.deliveryTime != null) ...[
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        'Delivery Time',
                        currentOrder.deliveryTime!,
                        Icons.access_time,
                      ),
                    ],
                    if (currentOrder.notes != null) ...[
                      const SizedBox(height: 12),
                      _buildDetailRow('Notes', currentOrder.notes!, Icons.note),
                    ],
                    const SizedBox(height: 24),

                    // Photo Preview
                    if (_photoPath != null) ...[
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_photoPath!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(Icons.image, size: 50),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Action Buttons
                    CustomButton(
                      text: 'Open in Google Maps',
                      onPressed: _openInGoogleMaps,
                      icon: Icons.map,
                    ),
                    const SizedBox(height: 12),
                    if (currentOrder.deliveryStatus ==
                        OrderStatus.received) ...[
                      // if (!isScheduledTimeReached) ...[
                      //   Text(
                      //     _scheduledTimeLabel != null
                      //         ? 'Scheduled for ${_scheduledTimeLabel!}. You can start the trip once this time is reached.'
                      //         : 'You can start the trip once the scheduled time arrives.',
                      //     style: TextStyle(
                      //       color: Colors.orange.shade700,
                      //       fontSize: 13,
                      //     ),
                      //   ),
                      //   const SizedBox(height: 8),
                      // ] else if (hasAnotherActiveTrip) ...[
                      //   Text(
                      //     'Finish your current trip before starting a new one.',
                      //     style: TextStyle(
                      //       color: Colors.orange.shade700,
                      //       fontSize: 13,
                      //     ),
                      //   ),
                      //   const SizedBox(height: 8),
                      // ],
                      CustomButton(
                        text: 'Start Trip',
                        onPressed: _startTrip,
                        icon: Icons.directions_car,
                      ),
                    ] else if (currentOrder.deliveryStatus ==
                        OrderStatus.shipped) ...[
                      CustomButton(
                        text:
                            _photoPath == null ? 'Take Photo' : 'Retake Photo',
                        onPressed: _takePhoto,
                        icon: Icons.camera_alt,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'Confirm Arrival',
                        onPressed: _photoPath != null ? _confirmArrival : null,
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showRescheduleDialog(context),
                              icon: const Icon(Icons.schedule),
                              label: const Text('Reschedule'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.blue,
                                side: const BorderSide(color: Colors.blue),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showClientNotRespondingDialog(context),
                              icon: const Icon(Icons.phone_disabled),
                              label: const Text('Client Not Responding'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.orange,
                                side: const BorderSide(color: Colors.orange),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRescheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Order'),
        content: const Text(
          'This will reschedule the order. Please contact the client to confirm the new delivery time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement reschedule API call
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order reschedule request sent'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }

  void _showClientNotRespondingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Client Not Responding'),
        content: const Text(
          'Mark this order as client not responding? This will notify the system and may require follow-up.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement client not responding API call
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Client not responding status updated'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
