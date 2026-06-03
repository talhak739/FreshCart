import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/data/repos/AuthRepo.dart';
import 'package:mart/ui/Auth/UserOrdersScreen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.key_outlined),
            title: const Text('Change Password'),
            onTap: () {
              Get.toNamed('/changePass');
            },
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Send Verification Email'),
            onTap: () {
              final email = FirebaseAuth.instance.currentUser?.email ?? '';
              Get.toNamed('/verify', arguments: {'email': email});
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('My Orders'),
            onTap: () {
              Get.to(() => UserOrdersScreen());
            },
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await AuthRepo().logout();
                Get.offAllNamed('/login');
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}