import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

// Keeps the cart. The cart is saved in Firestore: users/{uid}/cart
class CartProvider extends ChangeNotifier {
  List<CartItem> items = [];
  StreamSubscription? _cartSubscription;
  late final StreamSubscription _authSubscription;

  CartProvider() {
    // When the user logs in or out, start or stop listening to his cart.
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      _cartSubscription?.cancel();
      if (user == null) {
        items = [];
        notifyListeners();
        return;
      }
      _cartSubscription = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .snapshots()
          .listen((snapshot) {
        items = snapshot.docs
            .map((doc) => CartItem.fromMap(doc.id, doc.data()))
            .toList();
        notifyListeners();
      });
    });
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    _authSubscription.cancel();
    super.dispose();
  }

  // The user's cart collection in Firestore.
  CollectionReference<Map<String, dynamic>> get _cart => FirebaseFirestore
      .instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('cart');

  // Total price = sum of (price x quantity)
  double get total =>
      items.fold(0, (acc, item) => acc + item.price * item.quantity);

  // Number of all items (shown on the cart icon)
  int get count => items.fold(0, (acc, item) => acc + item.quantity);

  // Add one piece. If the product is already in the cart, quantity goes +1.
  // (merge: true + increment does both cases in one step)
  Future<void> add(Product product) {
    return _cart.doc(product.id).set({
      'title': product.title,
      'image': product.image,
      'price': product.price,
      'quantity': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  // change = +1 or -1
  Future<void> changeQuantity(CartItem item, int change) {
    final newQuantity = item.quantity + change;
    if (newQuantity < 1) return remove(item);
    return _cart.doc(item.id).update({'quantity': newQuantity});
  }

  Future<void> remove(CartItem item) => _cart.doc(item.id).delete();

  // Save the cart as an order, then empty the cart.
  // Everything is in one batch, so it all succeeds or all fails.
  Future<void> placeOrder() async {
    if (items.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    batch.set(_cart.parent!.collection('orders').doc(), {
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'date': FieldValue.serverTimestamp(),
    });
    for (final item in items) {
      batch.delete(_cart.doc(item.id));
    }
    await batch.commit();
  }
}
