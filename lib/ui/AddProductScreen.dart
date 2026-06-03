import 'dart:typed_data';

import 'package:cloudinary_sdk/cloudinary_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/Model/Product.dart';
import 'package:mart/data/repos/MediaRepo.dart';
import 'package:mart/data/repos/ProductRepo.dart';
import 'package:mart/ui/Auth/AdminDashboard.dart';
import 'package:flutter/foundation.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => AddProductScreenState();
}

class AddProductScreenState extends State<AddProductScreen> {
  final ProductRepo productRepo = Get.find();
  final MediaRepo mediaRepo = MediaRepo();
  final formKey = GlobalKey<FormState>();

  // Cloudinary credentials provided by user
  final Cloudinary cloudinary = Cloudinary.full(
    apiKey: '852535729166737',
    apiSecret: 'kLgENjXK6UK8Bwl8OW8buSfmdrA',
    cloudName: 'dtwm9m3fm',
  );

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  Uint8List? selectedImageBytes;

  bool isLoading = false;
  bool isUploadingImage = false;

  final List<String> categories = [
    'Fruits & Vegetables',
    'Dairy & Eggs',
    'Meat & Fish',
    'Bakery',
    'Beverages',
    'Snacks',
    'Household',
    'Personal Care',
  ];

  String selectedCategory = 'Fruits & Vegetables';

  Future<void> pickImage() async {
    try {
      final bytes = await mediaRepo.pickImageBytes();
      if (bytes != null) {
        setState(() {
          selectedImageBytes = bytes;
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<String?> uploadImageToCloudinary() async {
    if (selectedImageBytes == null) return null;

    try {
      setState(() => isUploadingImage = true);

      final response = await cloudinary.uploadResource(
        CloudinaryUploadResource(
          fileBytes: selectedImageBytes!,
          resourceType: CloudinaryResourceType.image,
          folder: 'products',
          fileName: 'product_${DateTime.now().millisecondsSinceEpoch}',
        ),
      );

      setState(() => isUploadingImage = false);

      if (response.isSuccessful && response.secureUrl != null) {
        return response.secureUrl;
      } else {
        Get.snackbar(
          'Error',
          response.error ?? 'Failed to upload image',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      setState(() => isUploadingImage = false);
      Get.snackbar(
        'Error',
        'Image upload failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    return null;
  }

  Future<void> addProduct() async {
    if (formKey.currentState!.validate()) {
      if (selectedImageBytes == null) {
        Get.snackbar(
          'Image Required',
          'Please select a product image before adding.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      try {
        setState(() => isLoading = true);

        final imageUrl = await uploadImageToCloudinary();
        if (imageUrl == null) {
          setState(() => isLoading = false);
          return;
        }

        final product = Product(
          id: '',
          name: nameController.text.trim(),
          description: descriptionController.text.trim(),
          price: double.parse(priceController.text),
          category: selectedCategory,
          stockQuantity: int.parse(stockController.text),
          isAvailable: true,
          createdAt: DateTime.now(),
          imageUrl: imageUrl,
        );

        final success = await productRepo.addProduct(product);

        setState(() => isLoading = false);

        if (success) {
          Get.back();
          Get.snackbar(
            'Success',
            'Product added successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'Error',
            'Failed to add product',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        setState(() => isLoading = false);
        Get.snackbar('Error', 'Failed to add product: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              getImage(
                imageBytes: selectedImageBytes,
                isBusy: isLoading || isUploadingImage,
                onPick: pickImage,
              ),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_bag),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: priceController,
                      decoration: const InputDecoration(
                        labelText: 'Price (Rs.)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: TextFormField(
                      controller: stockController,
                      decoration: const InputDecoration(
                        labelText: 'Stock Quantity',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.inventory),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter stock quantity';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading || isUploadingImage ? null : addProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Add Product',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}