import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Model/CartItem.dart';
import '../Model/Product.dart';

class CartRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  CollectionReference get userCart {
    final userId = auth.currentUser?.uid;
    if (userId == null) throw Exception('User not logged in');
    return firestore.collection('users').doc(userId).collection('cart');
  }

  CollectionReference get products => firestore.collection('products');

  Stream<List<CartItem>> getCartItems() {
    return userCart.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CartItem.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<bool> addToCart(CartItem item) async {
    try {
      // Check stock before adding to cart
      final productDoc = await products.doc(item.productId).get();
      if (!productDoc.exists) {
        print('Product not found: ${item.productId}');
        return false;
      }

      final data = productDoc.data() as Map<String, dynamic>?;
      if (data == null) {
        print('Product data is null');
        return false;
      }

      final currentStock = data['stockQuantity'] ?? 0;
      if (currentStock <= 0) {
        print('Product out of stock');
        return false;
      }

      // Check if item already exists in cart
      final existingItem = await userCart
          .where('productId', isEqualTo: item.productId)
          .get();

      if (existingItem.docs.isNotEmpty) {
        // Check if total quantity exceeds stock
        final docId = existingItem.docs.first.id;
        final existingCartItem = CartItem.fromMap(
            existingItem.docs.first.data() as Map<String, dynamic>);
        final newTotalQuantity = existingCartItem.quantity + 1;

        if (newTotalQuantity > currentStock) {
          print('Cannot add more, only $currentStock items available');
          return false;
        }

        await userCart.doc(docId).update({
          'quantity': FieldValue.increment(1),
        });
      } else {
        // Check if quantity (default 1) exceeds stock
        if (1 > currentStock) {
          print('Cannot add, only $currentStock items available');
          return false;
        }

        await userCart.add(item.toMap());
      }
      return true;
    } catch (e) {
      print('Error adding to cart: $e');
      return false;
    }
  }

  Future<bool> updateCartItemQuantity(String productId, int quantity) async {
    try {
      // Check stock before updating
      final productDoc = await products.doc(productId).get();
      if (!productDoc.exists) {
        print('Product not found: $productId');
        return false;
      }

      final data = productDoc.data() as Map<String, dynamic>?;
      if (data == null) {
        print('Product data is null');
        return false;
      }

      final currentStock = data['stockQuantity'] ?? 0;

      if (quantity > currentStock) {
        print('Cannot update, only $currentStock items available');
        return false;
      }

      final item = await userCart
          .where('productId', isEqualTo: productId)
          .get();

      if (item.docs.isNotEmpty) {
        if (quantity <= 0) {
          // Remove item if quantity is 0 or negative
          await userCart.doc(item.docs.first.id).delete();
        } else {
          await userCart.doc(item.docs.first.id).update({
            'quantity': quantity,
          });
        }
      }
      return true;
    } catch (e) {
      print('Error updating cart: $e');
      return false;
    }
  }

  Future<bool> removeFromCart(String productId) async {
    try {
      final item = await userCart
          .where('productId', isEqualTo: productId)
          .get();

      if (item.docs.isNotEmpty) {
        await userCart.doc(item.docs.first.id).delete();
      }
      return true;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  Future<bool> clearCart() async {
    try {
      final items = await userCart.get();
      for (var doc in items.docs) {
        await doc.reference.delete();
      }
      return true;
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  // Check if all items in cart are available in stock
  Future<bool> validateCartStock() async {
    try {
      final items = await userCart.get();

      for (var doc in items.docs) {
        final cartItem = CartItem.fromMap(doc.data() as Map<String, dynamic>);
        final productDoc = await products.doc(cartItem.productId).get();

        if (!productDoc.exists) {
          return false;
        }

        final data = productDoc.data() as Map<String, dynamic>?;
        if (data == null) {
          return false;
        }

        final currentStock = data['stockQuantity'] ?? 0;
        if (cartItem.quantity > currentStock) {
          return false;
        }
      }
      return true;
    } catch (e) {
      print('Error validating cart stock: $e');
      return false;
    }
  }
}