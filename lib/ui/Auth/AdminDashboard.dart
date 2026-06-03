import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mart/data/repos/AuthRepo.dart';
import 'package:mart/ui/Auth/AdminVM.dart';
import 'package:mart/ui/Auth/ManageProductsScreen.dart';
import 'package:mart/ui/OrdersScreen.dart';

/// Image selector widget used on admin screens (e.g., Add Product).
/// Shows preview if bytes provided and uses kIsWeb to tweak helper text.
Widget getImage({
  required Uint8List? imageBytes,
  required bool isBusy,
  required VoidCallback onPick,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Product Image',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          color: Colors.grey.shade100,
        ),
        child: imageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  imageBytes,
                  fit: BoxFit.cover,
                ),
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.image_outlined,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text(
                      kIsWeb
                          ? 'Click to choose an image'
                          : 'Tap to choose from gallery',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onPick,
              icon: const Icon(Icons.photo_library),
              label: Text(kIsWeb ? 'Choose Image' : 'Pick from device'),
            ),
          ),
          if (isBusy) ...[
            const SizedBox(width: 12),
            const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ],
      ),
      const SizedBox(height: 20),
    ],
  );
}

class AdminDashboard extends StatelessWidget {
  final AdminVM vm = Get.find();

  AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthRepo().logout();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dashboard Stats with real-time updates
            Obx(() {
              if (vm.isStatsLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final stats = vm.dashboardStats;
              if (stats.isEmpty) {
                return const Center(child: Text('No data available'));
              }

              return GridView(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                children: [
                  buildStatCard(
                    'Products',
                    stats['productsCount']?.toString() ?? '0',
                    Icons.shopping_bag,
                    Colors.blue,
                  ),
                  buildStatCard(
                    'Total Orders',
                    stats['ordersCount']?.toString() ?? '0',
                    Icons.receipt,
                    Colors.green,
                  ),
                  buildStatCard(
                    'Today\'s Orders',
                    stats['todayOrders']?.toString() ?? '0',
                    Icons.today,
                    Colors.orange,
                  ),
                  buildStatCard(
                    'Revenue',
                    'Rs ${(stats['totalRevenue'] ?? 0).toStringAsFixed(2)}',
                    Icons.attach_money,
                    Colors.purple,
                  ),
                ],
              );
            }),

            const SizedBox(height: 24),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            GridView(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              children: [
                buildActionCard(
                  'Add Product',
                  Icons.add,
                  Colors.green,
                  () => Get.toNamed('/admin/add-product'),
                ),
                buildActionCard(
                  'Manage Products',
                  Icons.edit,
                  Colors.blue,
                      () => Get.to(() => ManageProductsScreen()),
                ),
                buildActionCard(
                  'View Orders',
                  Icons.list_alt,
                  Colors.orange,
                      () => Get.to(() => OrdersScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}