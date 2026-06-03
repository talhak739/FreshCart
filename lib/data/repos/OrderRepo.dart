import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import '../Model/Order.dart';
import '../Model/CartItem.dart';

class OrderRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  CollectionReference get orders => firestore.collection('orders');
  CollectionReference get products => firestore.collection('products');

  Future<String?> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    try {
      final user = auth.currentUser;
      if (user == null) return null;

      // Validate stock before creating order
      for (var item in items) {
        final hasStock = await checkStock(item.productId, item.quantity);
        if (!hasStock) {
          print('Insufficient stock for product: ${item.productId}');
          return null;
        }
      }

      // Update stock for each product
      for (var item in items) {
        await updateProductStock(item.productId, item.quantity);
      }

      final order = Order(
        id: '',
        userId: user.uid,
        userEmail: user.email ?? '',
        items: items,
        totalAmount: totalAmount,
        status: 'pending',
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
        orderDate: DateTime.now(),
      );

      final docRef = await orders.add(order.toMap());
      print('Order created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  Future<bool> checkStock(String productId, int requiredQuantity) async {
    try {
      final productDoc = await products.doc(productId).get();
      if (!productDoc.exists) return false;

      final data = productDoc.data() as Map<String, dynamic>?;
      if (data == null) return false;

      final currentStock = data['stockQuantity'] ?? 0;
      return currentStock >= requiredQuantity;
    } catch (e) {
      print('Error checking stock: $e');
      return false;
    }
  }


  Future<void> updateProductStock(String productId, int quantity) async {
    try {
      final productDoc = await products.doc(productId).get();
      if (productDoc.exists) {
        final data = productDoc.data() as Map<String, dynamic>?;
        if (data != null) {
          final currentStock = data['stockQuantity'] ?? 0;
          final newStock = currentStock - quantity;

          // Ensure stock doesn't go negative
          if (newStock < 0) {
            print('ERROR: Stock would go negative for product $productId');
            throw Exception('Stock cannot be negative');
          }

          await products.doc(productId).update({
            'stockQuantity': newStock,
            'isAvailable': newStock > 0,
          });

          print('Updated stock for product $productId: $currentStock -> $newStock');
        }
      }
    } catch (e) {
      print('Error updating product stock: $e');
      throw e;
    }
  }

  Stream<List<Order>> getUserOrders() {
    final userId = auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return orders
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Stream<List<Order>> getAllOrders() {
    return orders
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Order.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      print('Updating order $orderId to status: $status');

      // Get current order data
      final orderDoc = await orders.doc(orderId).get();
      if (!orderDoc.exists) {
        print('Order not found: $orderId');
        return false;
      }

      final data = orderDoc.data() as Map<String, dynamic>?;
      if (data == null) {
        print('Order data is null');
        return false;
      }

      // Update the order status
      await orders.doc(orderId).update({
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('Order $orderId status updated to $status');

      // If status changed to completed, the stream will automatically update revenue
      if (status == 'completed') {
        print('Order completed - revenue will update via stream');
      }

      return true;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  // Additional method to get revenue stream
  Stream<double> getRevenueStream() {
    return orders
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
      double totalRevenue = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data != null && data.containsKey('totalAmount')) {
          totalRevenue += (data['totalAmount'] ?? 0).toDouble();
        }
      }
      return totalRevenue;
    });
  }
}