import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'ResetVM.dart';

class ResetPass extends StatefulWidget {
   ResetPass({super.key});

  @override
  State<ResetPass> createState() => _ResetPassState();
}

class _ResetPassState extends State<ResetPass> {
   TextEditingController emailController = TextEditingController();


   @override
   void initState(){
     super.initState();
     emailController=TextEditingController(text: Get.parameters['email']);
   }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),


              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),

              const SizedBox(height: 40),

              Center(
                child: Column(
                  children: const [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Color(0xFFE6FBE6),
                      child: Icon(Icons.refresh, color: Colors.green, size: 35),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Forgot Password?",
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Enter the email address associated with "
                          "your account and we'll send you a link to reset it.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              const Text("Email Address"),
              const SizedBox(height: 5),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: "yourname@email.com",
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: ()  async {
                    var email = emailController.text.trim();

                    var success = await ResetVM().resetPassword(email);

                    if (success == true) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Password reset email sent successfully")),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("No user found with this email")),
                      );
                    }
                  },

                  child: const Text(
                    "Send Reset Link",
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
