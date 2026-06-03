import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/repos/CartRepo.dart';
import 'package:mart/data/repos/OrderRepo.dart';
import 'package:mart/data/Model/CartItem.dart';

class CartVM extends GetxController {
  final CartRepo cartRepo = Get.find();
  final OrderRepo orderRepo = Get.find();

  var cartItems = <CartItem>[].obs;
  var isLoading = true.obs;
  var isCheckingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCartItems();
  }

  void fetchCartItems() {
    cartRepo.getCartItems().listen((items) {
      cartItems.value = items;
      isLoading.value = false;
    });
  }

  double get subtotal {
    return cartItems.fold(0, (sum, item) => sum + item.total);
  }

  double get tax => subtotal * 0.18;
  double get deliveryCharge => subtotal > 500 ? 0 : 40;
  double get total => subtotal + tax + deliveryCharge;

  Future<bool> updateQuantity(String productId, int quantity) async {
    // Validate quantity is positive
    if (quantity < 1) {
      Get.snackbar(
        'Error',
        'Quantity must be at least 1',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    final success = await cartRepo.updateCartItemQuantity(productId, quantity);

    if (!success) {
      Get.snackbar(
        'Stock Limit',
        'Cannot add more items than available in stock',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    return success;
  }

  Future<bool> removeItem(String productId) async {
    return await cartRepo.removeFromCart(productId);
  }

  Future<bool> clearCart() async {
    return await cartRepo.clearCart();
  }

  Future<String?> checkout({
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    try {
      // Validate cart stock before checkout
      final isValid = await cartRepo.validateCartStock();
      if (!isValid) {
        Get.snackbar(
          'Stock Issue',
          'Some items in your cart are no longer available in sufficient quantity',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return null;
      }

      isCheckingOut.value = true;
      final orderId = await orderRepo.createOrder(
        items: cartItems,
        totalAmount: total,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );

      if (orderId != null) {
        await clearCart();
      } else {
        Get.snackbar(
          'Order Failed',
          'Failed to place order. Please check item availability.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      isCheckingOut.value = false;
      return orderId;
    } catch (e) {
      isCheckingOut.value = false;
      print('Error during checkout: $e');
      Get.snackbar(
        'Error',
        'Failed to place order: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }
}