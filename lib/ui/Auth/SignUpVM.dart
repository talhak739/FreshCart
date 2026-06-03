import 'package:firebase_auth/firebase_auth.dart';
import 'package:mart/data/repos/AuthRepo.dart';

class SignUpVM {

  Future<bool> signup(String email, String password, String fullName) async {
    try {
      await AuthRepo().signup(email, password, fullName);
      return true;
    } on FirebaseAuthException catch (e) {
      print("Sign up failed: ${e.message}");
      return false;
    }
  }

}