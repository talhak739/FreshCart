import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/binding/LoginBinding.dart';
import 'package:mart/binding/ProductBinding.dart';
import 'package:mart/binding/AdminBinding.dart';
import 'package:mart/ui/AddProductScreen.dart';
import 'package:mart/ui/Auth/AdminDashboard.dart';
import 'package:mart/ui/Auth/CartScreen.dart';
import 'package:mart/ui/Auth/ChangePasswordScreen.dart';
import 'package:mart/ui/Auth/CheckoutScreen.dart';
import 'package:mart/ui/Auth/EmailVerificationScreen.dart';
import 'package:mart/ui/Auth/ManageProductsScreen.dart';
import 'package:mart/ui/Auth/ProductDetailScreen.dart';
import 'package:mart/ui/Auth/ProductScreen.dart';
import 'package:mart/ui/Auth/ResetPass.dart';
import 'package:mart/ui/Auth/SignUpScreen.dart';
import 'package:mart/ui/Auth/UserOrdersScreen.dart';
import 'package:mart/ui/FirstPage.dart';
import 'package:mart/ui/OrdersScreen.dart';
import 'package:mart/ui/ProfileScreen.dart';
import 'firebase_options.dart';
import 'ui/Auth/LoginScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(GetMaterialApp(
    title: 'freshcart',
    initialRoute: '/login',
    getPages: [
      GetPage(name: '/login', page: () => LoginScreen(), binding: LoginBinding()),
      GetPage(name: '/signup', page: () => SignUpScreen()),
      GetPage(
        name: '/user-orders',
        page: () => UserOrdersScreen(),
      ),

      // SHOPPING ROUTES - Use ProductBinding
      GetPage(name: '/first', page: () => FirstScreen(), binding: ProductBinding()),
      GetPage(name: '/cart', page: () => CartScreen(), binding: ProductBinding()),
      GetPage(name: '/checkout', page: () => CheckoutScreen(), binding: ProductBinding()),
      GetPage(name: '/products', page: () => ProductScreen(), binding: ProductBinding()),
      GetPage(name: '/product-detail', page: () => ProductDetailScreen(), binding: ProductBinding()),
      GetPage(name: '/profile', page: () => ProfileScreen()),

      // AUTH ROUTES - No binding needed
      GetPage(name: '/reset', page: () => ResetPass()),
      GetPage(
        name: '/verify',
        page: () => EmailVerificationScreen(
          email: Get.arguments['email'] ?? '',
        ),
      ),
      GetPage(name: '/changePass', page: () => ChangePasswordScreen()),

      // ADMIN ROUTES - Use AdminBinding
      GetPage(name: '/admin', page: () => AdminDashboard(), binding: AdminBinding()),
      GetPage(name: '/admin/add-product', page: () => AddProductScreen(), binding: AdminBinding()),
      GetPage(name: '/admin/manage-products', page: () => ManageProductsScreen(), binding: AdminBinding()),
      GetPage(name: '/admin/orders', page: () => OrdersScreen(), binding: AdminBinding()),
    ],
  ));
}