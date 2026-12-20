import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import 'orders_screen.dart';

// User name, email, order history and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.teal.shade50,
            child: const Icon(Icons.person, size: 40, color: Colors.teal),
          ),
          const SizedBox(height: 12),
          // Read the user's name from Firestore. A stream (not a one-time read)
          // so the name appears even if it was saved a moment after sign up.
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
            builder: (context, snapshot) {
              final name = snapshot.data?.data()?['name'] ?? '';
              return Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              );
            },
          ),
          Text(
            user.email ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          // White card that holds the menu items
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: const Text('Order History'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.library_add),
                  title: const Text('Add sample products'),
                  subtitle: const Text('Safe to press again, no duplicates'),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await ProductService().addSampleProducts();
                      messenger.showSnackBar(const SnackBar(content: Text('Sample products added')));
                    } catch (e) {
                      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Logout'),
                  onTap: () => AuthService().logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
