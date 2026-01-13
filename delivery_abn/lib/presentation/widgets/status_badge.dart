import 'package:flutter/material.dart';

enum StatusType { maintenance, delivery }

class StatusBadge extends StatelessWidget {
  final String status;
  final StatusType type;

  const StatusBadge({
    super.key,
    required this.status,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor = Colors.white;

    if (type == StatusType.maintenance) {
      switch (status.toLowerCase()) {
        case 'pending':
          backgroundColor = Colors.orange;
          break;
        case 'processing':
          backgroundColor = Colors.blue;
          break;
        case 'done':
          backgroundColor = Colors.green;
          break;
        default:
          backgroundColor = Colors.grey;
      }
    } else {
      // Delivery status
      switch (status.toLowerCase()) {
        case 'pending':
          backgroundColor = Colors.grey;
          break;
        case 'received':
          backgroundColor = Colors.blue;
          break;
        case 'shipped':
          backgroundColor = Colors.orange;
          break;
        case 'delivered':
          backgroundColor = Colors.green;
          break;
        case 'cancelled':
          backgroundColor = Colors.red;
          break;
        default:
          backgroundColor = Colors.grey;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}






