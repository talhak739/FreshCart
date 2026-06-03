import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/repos/AuthRepo.dart';

class LoginVM extends GetxController {
  AuthRepo authRepo = Get.find();
  var isLoading = false.obs;

  Future<UserCredential?> login(String email, String password) async {
    isLoading.value = true;

    try {
      print('LOGIN: Attempting login for: $email');
      var result = await authRepo.login(email, password);
      print('LOGIN: Login successful for: $email');

      // TEMPORARY: Hardcoded admin check
      bool isAdmin = false;

      // Add your admin emails here
      List<String> adminEmails = [
        'admin@email.com',
      ];

      if (adminEmails.contains(email.toLowerCase())) {
        isAdmin = true;
        print('LOGIN: Hardcoded admin check: TRUE');
      } else {
        // Check Firestore for other users
        isAdmin = await authRepo.isAdmin();
        print('LOGIN: Firestore admin check: $isAdmin');
      }

      isLoading.value = false;

      if (isAdmin) {
        print('LOGIN: Redirecting to ADMIN dashboard');
        Get.offAllNamed('/admin');
      } else {
        print('LOGIN: Redirecting to USER shopping');
        Get.offAllNamed('/first');
      }

      return result;
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      print('LOGIN: Login failed: ${e.message}');
      ScaffoldMessenger.of(Get.context!).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Something went wrong')),
      );
      return null;
    }
  }
}