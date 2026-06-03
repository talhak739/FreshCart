import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/ui/Auth/ChangePassVM.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldPass = TextEditingController();
  final newPass = TextEditingController();
  final confirmPass = TextEditingController();

  bool showOld = false;
  bool showNew = false;
  bool showConfirm = false;

  final ChangePassVM _vm = ChangePassVM();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Old Password"),
            const SizedBox(height: 6),
            TextField(
              controller: oldPass,
              obscureText: !showOld,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(showOld ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showOld = !showOld),
                ),
                hintText: "Enter your old password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 18),

            const Text("New Password"),
            const SizedBox(height: 6),
            TextField(
              controller: newPass,
              obscureText: !showNew,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_reset),
                suffixIcon: IconButton(
                  icon: Icon(showNew ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showNew = !showNew),
                ),
                hintText: "Enter your new password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 18),

            const Text("Confirm New Password"),
            const SizedBox(height: 6),
            TextField(
              controller: confirmPass,
              obscureText: !showConfirm,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_reset),
                suffixIcon: IconButton(
                  icon: Icon(showConfirm ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showConfirm = !showConfirm),
                ),
                hintText: "Re-enter new password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final oldPassword = oldPass.text.trim();
                  final newPassword = newPass.text.trim();
                  final confirmPassword = confirmPass.text.trim();

                  if (newPassword != confirmPassword) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("New passwords do not match"),
                      ),
                    );
                    return;
                  }

                  if (newPassword.length < 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Password should be at least 6 characters"),
                      ),
                    );
                    return;
                  }

                  final error = await _vm.changePassword(
                    oldPassword: oldPassword,
                    newPassword: newPassword,
                  );

                  if (error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Password changed successfully"),
                      ),
                    );
                    Get.back();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Change Password"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
