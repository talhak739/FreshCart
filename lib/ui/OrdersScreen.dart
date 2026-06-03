import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/Model/Order.dart';
import 'package:mart/ui/Auth/AdminVM.dart';

class OrdersScreen extends StatelessWidget {
  final AdminVM vm = Get.find();

  OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
      ),
      body: Obx(() {
        if (vm.orders.isEmpty) {
          return const Center(
            child: Text('No orders yet'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: vm.orders.length,
          itemBuilder: (context, index) {
            final order = vm.orders[index];
            return buildOrderCard(order);
          },
        );
      }),
    );
  }

  Widget buildOrderCard(Order order) {
    final statusColors = {
      'pending': Colors.orange,
      'processing': Colors.blue,
      'completed': Colors.green,
      'cancelled': Colors.red,
    };

    final statusColor = statusColors[order.status] ?? Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(
            getStatusIcon(order.status),
            color: statusColor,
          ),
        ),
        title: Text(
          'Order #${order.id.substring(0, 8)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.userEmail),
            Text(
              'Rs ${order.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Items:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(item.productName),
                        ),
                        Text(
                          '${item.quantity} x Rs ${item.price.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 16),

                const Text(
                  'Details:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                buildDetailRow('Order Date:', formatDate(order.orderDate)),
                buildDetailRow('Status:', order.status.toUpperCase()),
                buildDetailRow('Payment:', order.paymentMethod),

                const SizedBox(height: 16),

                const Text(
                  'Shipping Address:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(order.shippingAddress),

                const SizedBox(height: 16),

                if (order.status != 'completed' && order.status != 'cancelled')
                  Row(
                    children: [
                      if (order.status == 'pending')
                        ElevatedButton(
                          onPressed: () async {
                            final success = await vm.updateOrderStatus(order.id, 'processing');
                            if (success) {
                              Get.snackbar(
                                'Success',
                                'Order status updated to processing',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                          child: const Text('Start Processing'),
                        ),

                      const SizedBox(width: 8),

                      if (order.status == 'processing')
                        ElevatedButton(
                          onPressed: () async {
                            final success = await vm.updateOrderStatus(order.id, 'completed');
                            if (success) {
                              Get.snackbar(
                                'Success',
                                'Order marked as completed. Revenue will update.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text('Mark as Completed'),
                        ),

                      const SizedBox(width: 8),

                      if (order.status != 'cancelled')
                        ElevatedButton(
                          onPressed: () async {
                            final success = await vm.updateOrderStatus(order.id, 'cancelled');
                            if (success) {
                              Get.snackbar(
                                'Success',
                                'Order cancelled',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Cancel Order'),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'processing':
        return Icons.settings;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.question_mark;
    }
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }
}