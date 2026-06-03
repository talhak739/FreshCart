import 'package:firebase_auth/firebase_auth.dart';
import 'package:mart/data/repos/AuthRepo.dart';

class EmailVM {
  final AuthRepo _authRepo = AuthRepo();

  Future<bool> sendVerificationEmail() async {
    try {
      await _authRepo.sendVerification();
      return true;
    } catch (e) {
      print('Failed to send verification email: $e');
      return false;
    }
  }

  Future<bool> isEmailVerified() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      return refreshedUser?.emailVerified ?? false;
    } catch (e) {
      print('Failed to check email verification: $e');
      return false;
    }
  }
}