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
      return _friendlyMessage(e);
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyMessage(e);
    }
  }

  Future<void> logout() => _auth.signOut();

  // Turns a Firebase error code into a short message the user understands.
  String _friendlyMessage(FirebaseException e) {
    switch (e.code) {
      case 'invalid-credential': // newer Firebase: wrong email OR wrong password
      case 'wrong-password':
      case 'user-not-found':
        return 'Wrong email or password';
      case 'invalid-email':
        return 'Enter a valid email';
      case 'email-already-in-use':
        return 'This email already has an account';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters)';
      case 'too-many-requests':
        return 'Too many attempts, try again later';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return 'Something went wrong, try again';
    }
  }
}
