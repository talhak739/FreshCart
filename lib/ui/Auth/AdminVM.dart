import 'package:get/get.dart';
import 'package:mart/data/repos/AdminRepo.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/data/Model/Product.dart';
import 'package:mart/data/Model/Order.dart';

class AdminVM extends GetxController {
  final AdminRepo adminRepo = Get.find();
  final ProductRepo productRepo = Get.find();
  final OrderRepo orderRepo = Get.find();

  var dashboardStats = {}.obs;
  var orders = <Order>[].obs;
  var products = <Product>[].obs;
  var isLoading = true.obs;
  var isStatsLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardStream();  // Use stream instead of future
    loadOrders();
    loadProducts();
  }

  void loadDashboardStream() {
    adminRepo.getDashboardStatsStream().listen((stats) {
      dashboardStats.value = stats;
      isStatsLoading.value = false;
      print('Dashboard stats updated: $stats');
    }, onError: (error) {
      print('Error in dashboard stream: $error');
      isStatsLoading.value = false;
    });
  }

  void loadOrders() {
    orderRepo.getAllOrders().listen((orderList) {
      orders.value = orderList;
    });
  }

  void loadProducts() {
    productRepo.getProducts().listen((productList) {
      products.value = productList;
    });
  }

  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      print('Updating order $orderId status to $status');
      final success = await orderRepo.updateOrderStatus(orderId, status);
      if (success) {
        print('Order status updated successfully');
        // The stream will automatically update the dashboard stats
      } else {
        print('Failed to update order status');
      }
      return success;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    final success = await productRepo.deleteProduct(productId);
    if (success) {
      loadProducts(); // Refresh products
    }
    return success;
  }

  Future<bool> updateProductStock(String productId, int newStock) async {
    final success = await productRepo.updateProduct(productId, {
      'stockQuantity': newStock,
      'isAvailable': newStock > 0,
    });
    if (success) {
      loadProducts(); // Refresh products
    }
    return success;
  }
}