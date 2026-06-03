import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/ui/Auth/SignUpVM.dart';
import 'LoginScreen.dart';

class SignUpScreen extends StatefulWidget {
   SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
   TextEditingController fullNameController = TextEditingController();
   TextEditingController emailController = TextEditingController();
   TextEditingController passwordController = TextEditingController();
   TextEditingController confirmPasswordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
    Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               SizedBox(height: 20),

              /// Back Button
              IconButton(
                icon:  Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),

               SizedBox(height: 10),
               Text(
                "Welcome!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
               Text(
                "Enter your details to create an account.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

               SizedBox(height: 30),

              /// Full Name
               Text("Full Name"),
               SizedBox(height: 5),
              TextField(
                controller: fullNameController,
                decoration: InputDecoration(
                  hintText: "Enter your full name",
                  prefixIcon:  Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

               SizedBox(height: 15),

              /// Email
               Text("Email Address"),
               SizedBox(height: 5),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: "Enter your email",
                  prefixIcon:  Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

               SizedBox(height: 15),

              /// Password
               Text("Password"),
               SizedBox(height: 5),
              TextField(
                controller: passwordController,
                obscureText: !isPasswordVisible,
                decoration: InputDecoration(
                  hintText: "Enter your password",
                  prefixIcon:  Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        isPasswordVisible = !isPasswordVisible;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

               SizedBox(height: 15),

              /// Confirm Password
               Text("Confirm Password"),
               SizedBox(height: 5),
              TextField(
                controller: confirmPasswordController,
                obscureText: !isConfirmPasswordVisible,
                decoration: InputDecoration(
                  hintText: "Confirm your password",
                  prefixIcon:  Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isConfirmPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        isConfirmPasswordVisible = !isConfirmPasswordVisible;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

               SizedBox(height: 25),

              /// Sign Up Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding:  EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    var email = emailController.text.trim();
                    var password = passwordController.text.trim();
                    var confirmPassword = confirmPasswordController.text.trim();
                    var fullName = fullNameController.text.trim();

                    if (password != confirmPassword) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Passwords do not match")),
                      );
                      return;
                    }

                    var result = await SignUpVM().signup(email, password, fullName);
                    if (result == true) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Verification email sent. Please verify to continue.")),
                      );
                      Get.toNamed('/verify', arguments: {'email': email});
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Sign up failed")),
                      );
                    }
                  }
                  ,
                  child:  Text("Sign Up", style: TextStyle(fontSize: 16)),
                ),
              ),

               SizedBox(height: 20),

              /// Go to Login
              Center(
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed('/login');
                  },
                  child:  Text(
                    "Already have an account? Log In",
                    style: TextStyle(color: Colors.green),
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
