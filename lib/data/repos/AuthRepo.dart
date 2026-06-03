import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepo {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<UserCredential> login(String email, String password) async {
    return await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> signup(String email, String password, String fullName) async {
    final userCredential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await firestore.collection('users').doc(userCredential.user!.uid).set({
      'uid': userCredential.user!.uid,
      'email': email,
      'fullName': fullName,
      'role': 'user',
      'createdAt': DateTime.now().toIso8601String(),
    });

    return userCredential;
  }

  Future<void> resetPassword(String email) async {
    return await auth.sendPasswordResetEmail(email: email);
  }

  Future<void> sendVerification() async {
    return await auth.currentUser!.sendEmailVerification();
  }

  Future<void> logout() async {
    return await auth.signOut();
  }

  Future<bool> isAdmin() async {
    final user = auth.currentUser;
    if (user == null) {
      print('AUTH: No user logged in');
      return false;
    }

    print('AUTH: Checking user document for UID: ${user.uid}');

    try {
      final doc = await firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        print('AUTH: User document does not exist in Firestore');
        print('AUTH: User UID: ${user.uid}');
        return false;
      }

      final data = doc.data() as Map<String, dynamic>?;
      print('AUTH: User document data: $data');

      if (data == null) {
        print('AUTH: User document data is null');
        return false;
      }

      final role = data['role'];
      print('AUTH: User role from Firestore: $role');

      final isAdmin = role == 'admin';
      print('AUTH: Final isAdmin result: $isAdmin');

      return isAdmin;
    } catch (e) {
      print('AUTH: Error checking admin status: $e');
      return false;
    }
  }
}