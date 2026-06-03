import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mart/ui/Auth/LoginVM.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  LoginVM loginVM = Get.find();

  bool isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40),

              /// Logo and Title
              Center(
                child: Column(
                  children:  [
                    Icon(Icons.shopping_cart, size: 50, color: Colors.green),
                    SizedBox(height: 10),
                    Text(
                      "FreshCart",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Let's get shopping.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 40),

              /// Email
              Text("Email Address"),
              SizedBox(height: 5),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: "Enter your email",
                  prefixIcon:  Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),

              SizedBox(height: 8),

              /// Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed('/reset', parameters: {'email': emailController.text});
                  },
                  child:  Text(
                    "Forgot Password?",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ),

              SizedBox(height: 25),

              /// Login Button
              Obx(() {
                if (loginVM.isLoading.value == true) {
                  return Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                          strokeWidth: 3,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Logging in...",
                          style: TextStyle(color: Colors.green),
                        ),
                      ],
                    ),
                  );
                } else {
                  return SizedBox(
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
                        loginVM.login(emailController.text, passwordController.text);
                      },
                      child:  Center(child: Text("Log In", style: TextStyle(fontSize: 16))),
                    ),
                  );
                }
              }),

              SizedBox(height: 25),

              /// Register Navigation
              Center(
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed('/signup');
                  },
                  child:  Text(
                    "Don't have an account? Sign Up",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}