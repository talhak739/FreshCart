import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/ui/Auth/EmailVM.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({Key? key, required this.email})
      : super(key: key);

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final EmailVM _emailVM = EmailVM();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            const Icon(Icons.mark_email_read,
                color: Colors.green, size: 85),
            const SizedBox(height: 20),

            Text(
              "Verify Your Email",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Text(
              "A verification link has been sent to:",
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              widget.email,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 20),
            const Text(
              "Please verify your email to continue.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 40),

            /// Send link button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final success = await _emailVM.sendVerificationEmail();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? "Verification email sent again"
                            : "Failed to send verification email",
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Resend Verification Email"),
              ),
            ),

            const SizedBox(height: 15),

            /// Check verification
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  final verified = await _emailVM.isEmailVerified();
                  if (verified) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Email verified!"),
                      ),
                    );
                    Get.offAllNamed('/first');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Email is not verified yet"),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("I have verified"),
              ),
            ),

            const Spacer(),

            TextButton(
              onPressed: () => Get.back(),
              child: const Text("Done"),
            ),

            const SizedBox(height: 20)
          ],
        ),
      ),
    );
  }
}
