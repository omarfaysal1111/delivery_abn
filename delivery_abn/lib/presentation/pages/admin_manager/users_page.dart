import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/admin_manager/admin_manager_bloc.dart';
import '../../../domain/entities/user.dart';
import '../../../core/constants/user_roles.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _hasMore = true;
  String? _roleFilter;
  bool? _isActiveFilter;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadUsers({bool refresh = false}) {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    context.read<AdminManagerBloc>().add(
          LoadUsersEvent(
            role: _roleFilter,
            isActive: _isActiveFilter,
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
        _loadUsers();
      }
    }
  }

  Future<void> _refresh() async {
    _loadUsers(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users Management'),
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
          if (state is AdminManagerLoading && state is! UsersLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AdminManagerError) {
            return ErrorRetry(
              message: state.message,
              onRetry: () => _refresh(),
            );
          }

          final users = state is UsersLoaded ? state.users : <User>[];

          if (users.isEmpty && state is! AdminManagerLoading) {
            return const EmptyState(
              icon: Icons.people,
              title: 'No users found',
              message: 'There are no users to display',
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: users.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == users.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final user = users[index];
                return _buildUserCard(context, user);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, User user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U'),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Email: ${user.email}'),
            if (user.phone.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Phone: ${user.phone}'),
            ],
            const SizedBox(height: 8),
            Chip(
              label: Text(user.role.displayName),
              backgroundColor: _getRoleColor(user.role),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.adminManager:
        return Colors.purple.shade100;
      case UserRole.generalDistributor:
        return Colors.blue.shade100;
      case UserRole.regionalManager:
        return Colors.green.shade100;
      case UserRole.workshopManager:
        return Colors.orange.shade100;
      case UserRole.deliveryWorker:
        return Colors.teal.shade100;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Users'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _roleFilter,
              decoration: const InputDecoration(
                labelText: 'Role',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                ...UserRole.values.map((role) {
                  return DropdownMenuItem<String>(
                    value: role.value,
                    child: Text(role.displayName),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _roleFilter = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<bool>(
              value: _isActiveFilter,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(value: true, child: Text('Active')),
                DropdownMenuItem(value: false, child: Text('Inactive')),
              ],
              onChanged: (value) {
                setState(() {
                  _isActiveFilter = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _roleFilter = null;
                _isActiveFilter = null;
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

