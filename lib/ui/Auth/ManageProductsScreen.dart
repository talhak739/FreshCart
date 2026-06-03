import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/ui/Auth/AdminVM.dart';

import '../../data/Model/Product.dart';

class ManageProductsScreen extends StatelessWidget {
  final AdminVM vm = Get.find();

  ManageProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
      ),
      body: Obx(() {
        if (vm.products.isEmpty) {
          return const Center(
            child: Text('No products available'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: vm.products.length,
          itemBuilder: (context, index) {
            final product = vm.products[index];
            return buildProductCard(product);
          },
        );
      }),
    );
  }

  Widget buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.green[50],
              backgroundImage: (product.imageUrl ?? '').isNotEmpty
                  ? NetworkImage(product.imageUrl!)
                  : null,
              child: (product.imageUrl ?? '').isNotEmpty
                  ? null
                  : Icon(Icons.shopping_bag, color: Colors.green[700]),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Rs.${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Stock: ${product.stockQuantity}',
                        style: TextStyle(
                          color: product.stockQuantity > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit_stock',
                  child: Row(
                    children: [
                      Icon(Icons.inventory, size: 20),
                      SizedBox(width: 8),
                      Text('Update Stock'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) async {
                if (value == 'edit_stock') {
                  await showUpdateStockDialog(product);
                } else if (value == 'delete') {
                  await deleteProduct(product);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showUpdateStockDialog(Product product) async {
    final stockController = TextEditingController(
      text: product.stockQuantity.toString(),
    );

    await Get.dialog(
      AlertDialog(
        title: const Text('Update Stock'),
        content: TextFormField(
          controller: stockController,
          decoration: const InputDecoration(
            labelText: 'Stock Quantity',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(stockController.text);
              if (newStock != null) {
                await vm.updateProductStock(product.id, newStock);
                Get.back();
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> deleteProduct(Product product) async {
    final confirmed = await Get.dialog(
      AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await vm.deleteProduct(product.id);
    }
  }
}