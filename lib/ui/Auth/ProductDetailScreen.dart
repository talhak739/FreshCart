import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/Model/Product.dart';
import 'package:mart/ui/Auth/ProductVM.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductVM vm = Get.find();

  ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = Get.arguments['product'] as Product?;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Product Not Found'),
        ),
        body: const Center(
          child: Text('Product information not available'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              child: SizedBox(
                height: 240,
                width: double.infinity,
                child: (product.imageUrl ?? '').isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.green[50],
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 80,
                            color: Colors.green[700],
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.green[50],
                        child: Center(
                          child: Icon(
                            Icons.shopping_bag,
                            size: 100,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Rs ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    product.description,
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text(
                        'Category: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Chip(
                        label: Text(product.category),
                        backgroundColor: Colors.green[50],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text(
                        'Availability: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        product.isAvailable ? 'In Stock' : 'Out of Stock',
                        style: TextStyle(
                          color: product.isAvailable ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Show stock quantity
                  Row(
                    children: [
                      const Text(
                        'Stock Available: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${product.stockQuantity} items',
                        style: TextStyle(
                          color: product.stockQuantity > 10
                              ? Colors.green
                              : product.stockQuantity > 0
                              ? Colors.orange
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  if (product.stockQuantity > 0 && product.stockQuantity <= 10)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Only ${product.stockQuantity} left! Order soon.',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: product.isAvailable && product.stockQuantity > 0
                  ? () async {
                final success = await vm.addToCart(product);
                if (success) {
                  Get.snackbar(
                    'Success',
                    'Added ${product.name} to cart',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                }
              }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: product.isAvailable && product.stockQuantity > 0
                    ? Colors.green
                    : Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                product.isAvailable && product.stockQuantity > 0
                    ? 'Add to Cart'
                    : 'Out of Stock',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}