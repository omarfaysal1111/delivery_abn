import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';
import '../../bloc/admin_manager/admin_manager_bloc.dart';
import '../../../domain/entities/city.dart';
import '../../../domain/entities/workshop.dart';

class CitiesWorkshopsPage extends StatefulWidget {
  const CitiesWorkshopsPage({super.key});

  @override
  State<CitiesWorkshopsPage> createState() => _CitiesWorkshopsPageState();
}

class _CitiesWorkshopsPageState extends State<CitiesWorkshopsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<AdminManagerBloc>().add(const LoadCitiesEvent());
    context.read<AdminManagerBloc>().add(const LoadWorkshopsEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cities & Workshops'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Cities', icon: Icon(Icons.location_city)),
            Tab(text: 'Workshops', icon: Icon(Icons.build)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCitiesTab(),
          _buildWorkshopsTab(),
        ],
      ),
    );
  }

  Widget _buildCitiesTab() {
    return BlocBuilder<AdminManagerBloc, AdminManagerState>(
      builder: (context, state) {
        if (state is AdminManagerLoading && state is! CitiesLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AdminManagerError) {
          return ErrorRetry(
            message: state.message,
            onRetry: () {
              context.read<AdminManagerBloc>().add(const LoadCitiesEvent());
            },
          );
        }

        final cities = state is CitiesLoaded ? state.cities : <City>[];

        if (cities.isEmpty) {
          return const EmptyState(
            icon: Icons.location_city,
            title: 'No cities',
            message: 'There are no cities to display',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AdminManagerBloc>().add(const LoadCitiesEvent());
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cities.length,
            itemBuilder: (context, index) {
              final city = cities[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.location_city),
                  title: Text(
                    city.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: city.region != null
                      ? Text('Region: ${city.region}')
                      : null,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildWorkshopsTab() {
    return BlocBuilder<AdminManagerBloc, AdminManagerState>(
      builder: (context, state) {
        if (state is AdminManagerLoading && state is! WorkshopsLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AdminManagerError) {
          return ErrorRetry(
            message: state.message,
            onRetry: () {
              context.read<AdminManagerBloc>().add(const LoadWorkshopsEvent());
            },
          );
        }

        final workshops = state is WorkshopsLoaded ? state.workshops : <Workshop>[];

        if (workshops.isEmpty) {
          return const EmptyState(
            icon: Icons.build,
            title: 'No workshops',
            message: 'There are no workshops to display',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AdminManagerBloc>().add(const LoadWorkshopsEvent());
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: workshops.length,
            itemBuilder: (context, index) {
              final workshop = workshops[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.build),
                  title: Text(
                    workshop.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (workshop.region != null) Text('Region: ${workshop.region}'),
                      if (workshop.cityId != null) Text('City ID: ${workshop.cityId}'),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

