import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../bloc/workshop_manager/workshop_manager_bloc.dart';
import '../../../domain/entities/maintenance_request.dart';
import '../../../domain/entities/comment.dart';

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
  final TextEditingController _commentController = TextEditingController();
  String? _selectedStatus;
  List<Comment> _comments = [];

  @override
  void initState() {
    super.initState();
    context.read<WorkshopManagerBloc>().add(LoadMaintenanceRequestDetailEvent(widget.requestId));
    context.read<WorkshopManagerBloc>().add(LoadCommentsEvent(widget.requestId));
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _updateStatus() {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a status'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<WorkshopManagerBloc>().add(
          UpdateStatusEvent(
            requestId: widget.requestId,
            status: _selectedStatus!,
          ),
        );
  }

  void _markDone() {
    context.read<WorkshopManagerBloc>().add(
          MarkDoneEvent(widget.requestId),
        );
  }

  void _addComment() {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a comment'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<WorkshopManagerBloc>().add(
          AddCommentEvent(
            requestId: widget.requestId,
            comment: _commentController.text.trim(),
          ),
        );
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
      ),
      body: BlocConsumer<WorkshopManagerBloc, WorkshopManagerState>(
        listener: (context, state) {
          if (state is WorkshopManagerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is StatusUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Status updated successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.read<WorkshopManagerBloc>().add(
                  LoadMaintenanceRequestDetailEvent(widget.requestId),
                );
          } else if (state is RequestMarkedDone) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Request marked as done'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is CommentAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Comment added successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.read<WorkshopManagerBloc>().add(
                  LoadCommentsEvent(widget.requestId),
                );
          } else if (state is CommentsLoaded) {
            setState(() {
              _comments = state.comments;
            });
          }
        },
        builder: (context, state) {
          if (state is WorkshopManagerLoading && state is! MaintenanceRequestDetailLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WorkshopManagerError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<WorkshopManagerBloc>().add(
                            LoadMaintenanceRequestDetailEvent(widget.requestId),
                          );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show loading if initial state or loading (but not if we already have the detail loaded)
          if (state is WorkshopManagerInitial || 
              (state is WorkshopManagerLoading && state is! MaintenanceRequestDetailLoaded)) {
            return const Center(child: CircularProgressIndicator());
          }

          // Check if we have the detail loaded
          if (state is MaintenanceRequestDetailLoaded) {
            final request = state.request;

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
                              request.requestNumber ?? 'Request #${request.id}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            StatusBadge(
                              status: request.status.name,
                              type: StatusType.maintenance,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Customer', request.customerName ?? 'N/A', Icons.person),
                        const SizedBox(height: 12),
                        _buildDetailRow('Phone', request.customerPhone ?? 'N/A', Icons.phone),
                        const SizedBox(height: 12),
                        _buildDetailRow('Address', request.address ?? 'N/A', Icons.location_on),
                        if (request.cityName != null) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('City', request.cityName!, Icons.location_city),
                        ],
                        if (request.workshopName != null) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Workshop', request.workshopName!, Icons.build),
                        ],
                        if (request.notes != null && request.notes!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildDetailRow('Notes', request.notes!, Icons.note),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Status Update Section
                if (request.status.name != 'done')
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Update Status',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Select Status',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'pending', child: Text('Pending')),
                              DropdownMenuItem(value: 'processing', child: Text('Processing')),
                              DropdownMenuItem(value: 'done', child: Text('Done')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedStatus = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'Update Status',
                                  onPressed: _updateStatus,
                                  icon: Icons.update,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  text: 'Mark Done',
                                  onPressed: _markDone,
                                  icon: Icons.check_circle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                // Comments Section
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comments',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _commentController,
                                label: 'Add Comment',
                                hint: 'Enter your comment...',
                                maxLines: 3,
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              icon: const Icon(Icons.send),
                              onPressed: _addComment,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_comments.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text('No comments yet'),
                            ),
                          )
                        else
                          ..._comments.map((comment) => _buildCommentCard(comment)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
          }

          // Fallback: show loading if we reach here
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

  Widget _buildCommentCard(Comment comment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: Text(
          comment.userName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(comment.comment),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy HH:mm').format(comment.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

