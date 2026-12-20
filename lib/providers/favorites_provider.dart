import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Keeps the favorite product ids. Saved in Firestore: users/{uid}/favorites
class FavoritesProvider extends ChangeNotifier {
  Set<String> ids = {};
  StreamSubscription? _favoritesSubscription;
  late final StreamSubscription _authSubscription;

  FavoritesProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      _favoritesSubscription?.cancel();
      if (user == null) {
        ids = {};
        notifyListeners();
        return;
      }
      _favoritesSubscription = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .snapshots()
          .listen((snapshot) {
        ids = snapshot.docs.map((doc) => doc.id).toSet();
        notifyListeners();
      });
    });
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    _authSubscription.cancel();
    super.dispose();
  }

  bool isFavorite(String productId) => ids.contains(productId);

  // Add to favorites if it is not there, remove it if it is there.
  Future<void> toggle(String productId) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('favorites')
        .doc(productId);
    if (isFavorite(productId)) {
      await ref.delete();
    } else {
      await ref.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }
}
