import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

// Keeps the cart. The cart is saved in Firestore: users/{uid}/cart
class CartProvider extends ChangeNotifier {
  List<CartItem> items = [];
  StreamSubscription? _subscription;

  CartProvider() {
    // When the user logs in or out, start or stop listening to his cart.
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _subscription?.cancel();
      if (user == null) {
        items = [];
        notifyListeners();
        return;
      }
      _subscription = FirebaseFirestore.instance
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

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _cart => FirebaseFirestore
      .instance
      .collection('users')
      .doc(_uid)
      .collection('cart');

  // Total price = sum of (price x quantity)
  double get total =>
      items.fold(0, (sum, item) => sum + item.price * item.quantity);

  // Number of all items (shown on the cart icon)
  int get count => items.fold(0, (sum, item) => sum + item.quantity);

  Future<void> add(Product product) async {
    final ref = _cart.doc(product.id);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.update({'quantity': FieldValue.increment(1)});
    } else {
      await ref.set({
        'title': product.title,
        'image': product.image,
        'price': product.price,
        'quantity': 1,
      });
    }
  }

  // change = +1 or -1
  Future<void> changeQuantity(CartItem item, int change) async {
    final newQuantity = item.quantity + change;
    if (newQuantity < 1) {
      await remove(item);
    } else {
      await _cart.doc(item.id).update({'quantity': newQuantity});
    }
  }

  Future<void> remove(CartItem item) => _cart.doc(item.id).delete();

  // Save the cart as an order, then empty the cart.
  Future<void> placeOrder() async {
    final cartItems = List<CartItem>.from(items);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('orders')
        .add({
      'items': cartItems.map((item) => item.toMap()).toList(),
      'total': total,
      'date': FieldValue.serverTimestamp(),
    });
    for (final item in cartItems) {
      await _cart.doc(item.id).delete();
    }
  }
}
