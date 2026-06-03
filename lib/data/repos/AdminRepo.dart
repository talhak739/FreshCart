import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference get users => firestore.collection('users');
  CollectionReference get products => firestore.collection('products');
  CollectionReference get orders => firestore.collection('orders');

  Stream<List<Map<String, dynamic>>> getAllUsers() {
    return users.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        return {
          'id': doc.id,
          if (data != null) ...data,
        };
      }).toList();
    });
  }

  Future<bool> updateUserRole(String userId, String role) async {
    try {
      await users.doc(userId).update({
        'role': role,
      });
      return true;
    } catch (e) {
      print('Error updating user role: $e');
      return false;
    }
  }

  Stream<Map<String, dynamic>> getDashboardStatsStream() {
    return orders.snapshots().asyncMap((ordersSnapshot) async {
      try {
        final productsCount = await products.get();
        final ordersCount = ordersSnapshot;
        final usersCount = await users.get();

        final today = DateTime.now();
        final startOfDay = DateTime(today.year, today.month, today.day);

        int todayOrders = 0;
        for (var doc in ordersCount.docs) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null) {
            final orderDateStr = data['orderDate'];
            if (orderDateStr != null) {
              try {
                final orderDate = DateTime.parse(orderDateStr);
                if (orderDate.isAfter(startOfDay)) {
                  todayOrders++;
                }
              } catch (e) {
                print('Error parsing date: $e');
              }
            }
          }
        }

        double totalRevenue = 0;
        for (var doc in ordersCount.docs) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null) {
            final status = data['status'];
            final totalAmount = data['totalAmount'];
            if (status == 'completed' && totalAmount != null) {
              totalRevenue += (totalAmount).toDouble();
            }
          }
        }

        return {
          'productsCount': productsCount.docs.length,
          'ordersCount': ordersCount.docs.length,
          'usersCount': usersCount.docs.length,
          'todayOrders': todayOrders,
          'totalRevenue': totalRevenue,
        };
      } catch (e) {
        print('Error getting dashboard stats: $e');
        return {};
      }
    });
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final productsCount = await products.get();
      final ordersCount = await orders.get();
      final usersCount = await users.get();

      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final todayOrders = await orders
          .where('orderDate', isGreaterThan: startOfDay.toIso8601String())
          .get();

      final completedOrders = await orders
          .where('status', isEqualTo: 'completed')
          .get();

      double totalRevenue = 0;
      for (var doc in completedOrders.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data != null && data.containsKey('totalAmount')) {
          totalRevenue += (data['totalAmount'] ?? 0).toDouble();
        }
      }

      return {
        'productsCount': productsCount.docs.length,
        'ordersCount': ordersCount.docs.length,
        'usersCount': usersCount.docs.length,
        'todayOrders': todayOrders.docs.length,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return {};
    }
  }
}