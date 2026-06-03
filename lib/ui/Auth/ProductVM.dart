import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/data/repos/CartRepo.dart';
import 'package:mart/data/Model/Product.dart';
import 'package:mart/data/Model/CartItem.dart';

class ProductVM extends GetxController {
  final ProductRepo productRepo = Get.find();
  final CartRepo cartRepo = Get.find();

  var products = <Product>[].obs;
  var filteredProducts = <Product>[].obs;
  var categories = <String>[].obs;
  var selectedCategory = 'All'.obs;
  var isLoading = true.obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      productRepo.getProducts().listen((productList) {
        products.value = productList;
        filterProducts();
        extractCategories();
        isLoading.value = false;
      });
    } catch (e) {
      isLoading.value = false;
      print('Error fetching products: $e');
    }
  }

  void extractCategories() {
    final allCategories = products.map((p) => p.category).toSet().toList();
    categories.value = ['All', ...allCategories];
  }

  void filterProducts() {
    if (selectedCategory.value == 'All') {
      filteredProducts.value = products;
    } else {
      filteredProducts.value = products
          .where((p) => p.category == selectedCategory.value)
          .toList();
    }

    if (searchQuery.isNotEmpty) {
      filteredProducts.value = filteredProducts
          .where((p) =>
      p.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          p.description
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    filteredProducts.value =
        filteredProducts.where((p) => p.isAvailable).toList();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    filterProducts();
  }

  void search(String query) {
    searchQuery.value = query;
    filterProducts();
  }

  Future<bool> addToCart(Product product) async {
    try {
      // Check stock before adding to cart
      if (product.stockQuantity <= 0) {
        Get.snackbar(
          'Out of Stock',
          '${product.name} is out of stock',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      final cartItem = CartItem(
        productId: product.id,
        productName: product.name,
        price: product.price,
        quantity: 1,
      );

      final success = await cartRepo.addToCart(cartItem);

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
    } catch (e) {
      print('Error adding to cart: $e');
      Get.snackbar(
        'Error',
        'Failed to add item to cart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }
}