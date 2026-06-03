import 'package:firebase_auth/firebase_auth.dart';
import 'package:mart/data/repos/AuthRepo.dart';

class ResetVM {
  Future<bool> resetPassword(String email) async {
    try {
      await AuthRepo().resetPassword(email);
      return true;
    } on FirebaseAuthException catch (e) {
        print('No user found for that email.');
      }
      return false;
    }
  }