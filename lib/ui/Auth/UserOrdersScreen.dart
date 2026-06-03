import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/Model/Order.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/CartRepo.dart';
import 'package:mart/data/Model/CartItem.dart';

class UserOrdersScreen extends StatefulWidget {
  const UserOrdersScreen({super.key});

  @override
  State<UserOrdersScreen> createState() => _UserOrdersScreenState();
}

class _UserOrdersScreenState extends State<UserOrdersScreen> {
  final OrderRepo orderRepo = Get.find();
  final ProductRepo productRepo = Get.find();
  final CartRepo cartRepo = Get.find();

  List<Order> userOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserOrders();
  }

  void fetchUserOrders() {
    orderRepo.getUserOrders().listen((orders) {
      setState(() {
        userOrders = orders;
        isLoading = false;
      });
    });
  }

  Future<void> reorder(Order order) async {
    bool allAvailable = true;

    // Check if all items are available
    for (var item in order.items) {
      final product = await productRepo.getProductById(item.productId);
      if (product == null || !product.isAvailable || product.stockQuantity <= 0) {
        allAvailable = false;
        break;
      }
    }

    if (!allAvailable) {
      Get.snackbar(
        'Cannot Reorder',
        'Some items are out of stock',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Add all items to cart
    for (var item in order.items) {
      final cartItem = CartItem(
        productId: item.productId,
        productName: item.productName,
        price: item.price,
        quantity: item.quantity,
      );
      await cartRepo.addToCart(cartItem);
    }

    Get.snackbar(
      'Success',
      'Items added to cart for reorder',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    // Navigate to cart
    Get.toNamed('/cart');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userOrders.isEmpty
          ? const Center(
        child: Text('No orders yet'),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: userOrders.length,
        itemBuilder: (context, index) {
          final order = userOrders[index];
          return buildOrderCard(order);
        },
      ),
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
            Text(
              'Rs ${order.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Status: ${order.status.toUpperCase()}',
              style: TextStyle(
                color: statusColor,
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
                buildDetailRow('Payment:', order.paymentMethod),

                const SizedBox(height: 16),

                const Text(
                  'Shipping Address:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(order.shippingAddress),

                const SizedBox(height: 16),

                if (order.status == 'completed')
                  ElevatedButton(
                    onPressed: () => reorder(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text('Reorder'),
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