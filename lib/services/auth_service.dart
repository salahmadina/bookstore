import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Everything about sign up, login and logout.
// Sign up and login return an error message, or null if everything is OK.
class AuthService {
  final _auth = FirebaseAuth.instance;

  Future<String?> signUp(String name, String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Save the user's name and email in Firestore.
      await FirebaseFirestore.instance
          .collection('users')
          .doc(result.user!.uid)
          .set({'name': name, 'email': email});
      return null;
    } on FirebaseException catch (e) {
      // FirebaseException covers both Auth errors and Firestore errors.
      return e.message ?? 'Something went wrong, try again';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Something went wrong, try again';
    }
  }

  Future<void> logout() => _auth.signOut();
}
