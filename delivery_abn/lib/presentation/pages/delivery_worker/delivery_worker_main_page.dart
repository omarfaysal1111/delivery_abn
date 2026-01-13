import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../orders_page.dart';
import '../delivery_worker/delivered_orders_page.dart';
import '../delivery_worker/performance_page.dart';
import '../../bloc/auth/auth_bloc.dart';

class DeliveryWorkerMainPage extends StatefulWidget {
  const DeliveryWorkerMainPage({super.key});

  @override
  State<DeliveryWorkerMainPage> createState() => _DeliveryWorkerMainPageState();
}

class _DeliveryWorkerMainPageState extends State<DeliveryWorkerMainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const OrdersPage(),
    const DeliveredOrdersPage(),
    const PerformancePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Delivered',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Performance',
          ),
        ],
      ),
    );
  }
}

